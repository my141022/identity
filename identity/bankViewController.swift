//
//  bankViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2023/10/08.
//

import UIKit

class bankViewController: UIViewController {
    var parentviewcontroller : transfercashViewController!
    let menutableview = UITableView()
    var menu = ["三菱UFJ銀行","みずほ銀行","りそな銀行","埼玉りそな銀行","三井住友銀行","PayPay銀行","楽天銀行","ゆうちょ銀行"]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "銀行の選択"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        self.view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        
        self.setuptableview()

    }
    
    func setuptableview(){
        menutableview.frame = CGRect(x: 0, y: 130, width: screenWidth, height: screenHeight)
        menutableview.dataSource = self
        menutableview.delegate = self
        menutableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        menutableview.backgroundColor = mainColor
        self.view.addSubview(menutableview)
        
        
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


   
extension bankViewController: UITableViewDataSource, UITableViewDelegate {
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
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        50
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        self.parentviewcontroller.cell1.name2 = self.menu[indexPath.row]
        self.parentviewcontroller.cell1.rightname.text = self.menu[indexPath.row] + " >"
        self.parentviewcontroller.cell1.rightname.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        dismiss(animated: true)
    
    
    }
    
}


class bankViewController2 : bankViewController{
    
    override func viewDidLoad() {
        menu = ["普通預金","当座預金","貯蓄預金"]
        super.viewDidLoad()
        title = "口座種別の選択"
        

    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        self.parentviewcontroller.cell2.name2 = self.menu[indexPath.row]
        self.parentviewcontroller.cell2.rightname.text = self.menu[indexPath.row] + " >"
        self.parentviewcontroller.cell2.rightname.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        dismiss(animated: true)
    
    
    }
    
}
