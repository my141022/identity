//
//  settingViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2022/08/17.
//

import UIKit
import Firebase
import FirebaseAuth

class settingViewController: UIViewController{
    
    let settingmenu = ["ログアウト","アカウント削除","問い合わせ","ブロックリスト"]
    let settingtableview = UITableView()
    let verifiedview = EmailVerifiedViewController()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(verifiedview.view)
        title = "設定"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        self.view.backgroundColor = mainColor
        self.setuptableview()
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        
        
        
    }
    
    func setuptableview(){
        settingtableview.frame = CGRect(x: 0, y: 50, width: screenWidth, height: screenHeight)
        settingtableview.dataSource = self
        settingtableview.delegate = self
        settingtableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        settingtableview.backgroundColor = mainColor
        self.view.addSubview(settingtableview)
        view.bringSubviewToFront(verifiedview.view)
    }
    
    func logout(){
        if let user = Auth.auth().currentUser, user.isAnonymous == true {
            verifiedview.view.isHidden = false
            verifiedview.onlyEmailVerified()
        }else{
            let alert = UIAlertController(title: "アラート", message: "本当にログアウトしますか？", preferredStyle: .alert)
            let ok = UIAlertAction(title: "OK", style: .default){[self] _ in
                
                let storyBoard = UIStoryboard(name: "Main", bundle: nil)
                let viewController = storyBoard.instantiateViewController(withIdentifier: "Secondview")
                viewController.modalPresentationStyle = .fullScreen
                present(viewController, animated: true){
                    do {
                        try Auth.auth().signOut()
                    }
                    catch let error as NSError {
                        print(error)
                    }
                    storyboardclass.anonymousAuthentication()
                }
            }
            
            //ここから追加
            let cancel = UIAlertAction(title: "キャンセル", style: .cancel) { (acrion) in
            }
            alert.addAction(cancel)
            //ここまで追加
            alert.addAction(ok)
            present(alert, animated: true, completion: nil)
        }
    }
    
    func deleteacount(){
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "deleteacount") as! deleteacount
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
    }
    
    @objc func backhome(_ sender : Any) {
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromLeft
        view.window?.layer.add(transition, forKey: kCATransition)
        self.dismiss(animated: false, completion: nil)
    }
}
    
    extension settingViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return settingmenu.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Default", for: indexPath)
        for subview in cell.contentView.subviews{
            subview.removeFromSuperview()
        }
        cell.textLabel?.text = self.settingmenu[indexPath.row]
//        cell.backgroundColor = mainColor
        cell.textLabel?.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        
        cell.backgroundColor = .clear
        let cellBackgroundView = UIView()
        cellBackgroundView.backgroundColor = UIColor.init(red: 1, green: 1, blue: 1, alpha: 0.3)
        cell.selectedBackgroundView = cellBackgroundView
        
        return cell
    }
        
    func openExternalLink() {
        if let url = URL(string: "https://identity.pecori.jp/form.php") {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
        
    func blocklist(){
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "blocklist") as! blocklist
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
    }

    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        
        switch indexPath.row{
        case 0:
            logout()
        case 1:
            deleteacount()
        case 2:
            openExternalLink()
        case 3:
            blocklist()
        default:
            break
        }
        
    }
}
