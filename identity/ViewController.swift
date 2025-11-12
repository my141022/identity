//
//  ViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2022/04/24.
//


import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import PKHUD
import Foundation

class ViewController: UIViewController {
    
    let screenWidth = UIScreen.main.bounds.size.width
    let screenHeight = UIScreen.main.bounds.size.height
    let mainlabel = UILabel()
    let start = UIButton()
    let logexplain = UILabel()
    let bottomlabel = UILabel()
    let login = UIButton()
    var n = 0
    
    
    override func viewWillAppear(_ animated: Bool) {
        //        n += 1
        //        if ((Auth.auth().currentUser?.isEmailVerified) != nil) {
        //            if(n == 1){
        //                self.gomain()
        //            }
        //        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        NotificationCenter.default.addObserver(self,
//                                               selector: #selector(islogin(notification: )),
//                                               name: UIApplication.willEnterForegroundNotification,
//                                               object: nil
//        )
        //
        //                    do {
        //                        try Auth.auth().signOut()
        //                    }
        //                    catch let error as NSError {
        //                        print(error)
        //                    }
        //
        
        
        
        
        
        
        view.backgroundColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 1)
        
        mainlabel.frame = CGRect(x: screenWidth/7, y: screenHeight/8, width: screenWidth*5/7+10, height: screenHeight/4)
        mainlabel.text = "Sign In"
        mainlabel.textAlignment = .center
        mainlabel.textColor = UIColor(white: 1, alpha: 1)
        mainlabel.numberOfLines = 0
        mainlabel.font = mainlabel.font.withSize(0.08*screenWidth)
        //        センターのlabel
        
        
        
        start.setTitle("アカウント作成", for: .normal)
        start.frame = CGRect(x: screenWidth/9, y: screenHeight/2.2, width: screenWidth*7/9+10, height: 50)
        start.titleLabel?.font = .systemFont(ofSize: 0.05*screenWidth)
        start.setTitleColor(mainColor, for: .normal)
        start.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.9)
        start.layer.cornerRadius = screenWidth/16
        start.addTarget(self,
                        action: #selector(ViewController.goNext(_:)),
                        for: UIControl.Event.touchUpInside)
        //        センターのボタン
        
        login.setTitle("ログイン", for: .normal)
        login.setTitleColor(mainColor, for: .normal)
        start.frame = CGRect(x: screenWidth/9, y: screenHeight/2.2 + 20, width: screenWidth*7/9+10, height: 50)
        login.titleLabel?.font = .systemFont(ofSize: 0.04*screenWidth)
        login.layer.cornerRadius = screenWidth/16
        login.addTarget(self,
                        action: #selector(ViewController.gologin(_:)),
                        for: UIControl.Event.touchUpInside)
        login.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.9)
        
        
        
        
        
        view.addSubview(logexplain)
        view.addSubview(start)
        view.addSubview(mainlabel)
        view.addSubview(login)
        
    }
    
    
    
    @IBAction func goNext(_ sender: Any) {
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "Secondview")
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
        
    }
    
    @IBAction func gologin(_ sender: Any) {
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "loginview")
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
    }
    
    func gomain() {
        print("gomain")
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "MainViewController")
        
        viewController.modalPresentationStyle = .fullScreen
        present(viewController, animated: false, completion: nil)
        
    }
    
//    @objc func islogin(notification: Notification){
//        n += 1
//        if let verified = Auth.auth().currentUser?.isEmailVerified{
//            if (verified) {
//                if(n == 1){
//                    self.gomain()
//                }
//            }
//        }
//    }
    
    
    
    
    
}

