//
//  profitViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2022/08/17.
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import PKHUD

let commonpopdown = popdownview()

class profitViewController: UIViewController {
    let mainview  = UIView()
    let menutableview = UITableView()
    let menu = ["履歴","振込申請","振込申請履歴"]
    var profit : Int!
    var ActivityIndicator: UIActivityIndicatorView!
    let contentview = UIView()
    let profittext = UILabel()
    let border = CALayer()
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "売上"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        self.view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        self.setupload()
        self.setupmainview()
        self.setuptableview()
        self.navigationController?.view.addSubview(commonpopdown)

    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.setupload()
        self.setupmainview()
    }
    
    func setupmainview(){
        mainview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: 100)
        border.frame = CGRect(x: 0, y:mainview.frame.height, width: mainview.frame.width, height: 0.4)
        border.backgroundColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.4).cgColor
        mainview.layer.addSublayer(border)
        profittext.textColor = UIColor(cgColor: subcolor)
        profittext.textAlignment = .center
        profittext.frame = CGRect(x: 0, y: 30, width: screenWidth, height: 50)
        mainview.addSubview(profittext)
        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("profit").document("profit")
        db.getDocument { [self] (document, error) in
            if let document = document{
                if document.exists{
                    self.contentview.removeFromSuperview()
                    self.ActivityIndicator.stopAnimating()
                    self.profit = (document["profit"] as! Int)
                    profittext.text = "売上  \(document["profit"] ?? "エラー")円"
                }else{
                    profittext.text = "売上  0円"
                }
            }
        }
        
        
    }
    
    func setuptableview(){
        menutableview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        menutableview.dataSource = self
        menutableview.delegate = self
        menutableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        menutableview.backgroundColor = mainColor
        self.view.addSubview(menutableview)
        menutableview.tableHeaderView = mainview
        
        
    }
    
    func setupload(){
        contentview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        contentview.backgroundColor = mainColor
        self.ActivityIndicator = UIActivityIndicatorView()
        self.ActivityIndicator.frame = CGRect(x: screenWidth/2 - 25, y: screenHeight/2 - 25, width: 50, height: 50)
        self.ActivityIndicator.color = .white
            ActivityIndicator.startAnimating()
        self.contentview.addSubview(ActivityIndicator)
        self.view.addSubview(contentview)
    }
    
    func move() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "profithistryViewController") as! profithistryViewController
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
        
    }
    
    func move2() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "transfercashViewController") as! transfercashViewController
        viewController.profit = self.profit
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
        
    }
    
    func move3() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "transfercashhistryViewController") as! transfercashhistryViewController
        viewController.profit = self.profit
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


   
extension profitViewController: UITableViewDataSource, UITableViewDelegate {
func numberOfSections(in tableView: UITableView) -> Int {
    return 1
}

func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    return self.menu.count
}

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Default", for: indexPath)
        for subview in cell.contentView.subviews{
            subview.removeFromSuperview()
        }
        cell.textLabel?.text = self.menu[indexPath.row]
        cell.backgroundColor = mainColor
        cell.textLabel?.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        
        let cellBackgroundView = UIView()
        cellBackgroundView.backgroundColor = UIColor.init(red: 1, green: 1, blue: 1, alpha: 0.3)
        cell.selectedBackgroundView = cellBackgroundView
        
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    tableView.deselectRow(at: indexPath as IndexPath, animated: true)
    switch menu[indexPath.row]{
    case "履歴":
        move()
    case "振込申請":
        move2()
    case "振込申請履歴":
        move3()
    default:
        return
    }
    
    
    }
    
}


class popdownview : UIView{
    
    var intext = UILabel()
    
    init(){
        super.init(frame: CGRect.zero)
        setupview()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    func setupview(){
        self.frame = CGRect(x: 50, y: -40, width: screenWidth - 100, height: 40)
        self.layer.cornerRadius = 20
        self.backgroundColor = UIColor(red: 106/255, green: 110/255, blue: 130/255, alpha: 1)
        
        self.intext.textAlignment = .center
        self.intext.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        self.intext.frame = CGRect(x: 0, y: 0, width: self.frame.width, height: self.frame.height)
        self.addSubview(self.intext)
    }
    
    func popdown(){
        self.frame = CGRect(x: 50, y: -40, width: screenWidth - 100, height: 40)
        let animator = UIViewPropertyAnimator(duration: 1.0, curve: .easeOut) {

            self.frame.origin.y += 90
        }
        let animator2 = UIViewPropertyAnimator(duration: 1.0, curve: .easeIn) {
            // アニメーション対象のビュー
            self.frame.origin.y -= 90
        }
        animator.startAnimation()
        animator2.startAnimation(afterDelay: 6.0)
    }
    
}


