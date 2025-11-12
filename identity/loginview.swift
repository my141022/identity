//
//  Secondview.swift
//  identity
//
//  Created by 森脇悠太 on 2022/05/03.
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import PKHUD
import Foundation

let screenWidth : CGFloat = UIScreen.main.bounds.size.width
let screenHeight : CGFloat = UIScreen.main.bounds.size.height




class loginview: UIViewController, UITextFieldDelegate{
    
    let backbutton = UIButton()
    var errormessage3 = UILabel()
    var errormessage4 = UILabel()
    let email = UITextField()
    let password = UITextField()
    let signin = UIButton()
    var dissemail = ""
    var disspassword = ""
    var parentview : Secondview!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let mainlabel = UILabel()
        mainlabel.frame = CGRect(x: screenWidth/7, y: screenHeight/5 - 20, width: screenWidth*5/7+10, height: 100)
        mainlabel.text = "Log In"
        mainlabel.textAlignment = .center
        mainlabel.textColor = UIColor(white: 1, alpha: 1)
        mainlabel.numberOfLines = 0
        mainlabel.font = mainlabel.font.withSize(0.08*screenWidth)
        self.view.addSubview(mainlabel)
        
        self.view.backgroundColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 1)
        
        email.frame = CGRect(x: screenWidth/10, y: screenHeight/3 - 40, width: screenWidth*4/5, height: 50)
        email.attributedPlaceholder = NSAttributedString(
            string: "メールアドレスを入力",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor(white: 1, alpha: 0.45)]
        )
        
        email.keyboardType = .emailAddress
        email.borderStyle = .roundedRect
        email.returnKeyType = .done
        self.view.addSubview(email)
        email.delegate = self
        email.textColor = .white
        email.autocorrectionType = .no
        email.setUnderLine()
        
        
        password.frame = CGRect(x: screenWidth/10, y: screenHeight/3 + 100 - 40, width: screenWidth*4/5, height: 50)
        password.attributedPlaceholder = NSAttributedString(
            string: "パスワードを入力",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor(white: 1, alpha: 0.45)]
        )
        
        password.keyboardType = .alphabet
        password.borderStyle = .roundedRect
        password.returnKeyType = .done
        self.view.addSubview(email)
        // デリゲートを指定
        password.delegate = self
        password.textColor = .white
        password.isSecureTextEntry = true
        password.setUnderLine()
        password.autocorrectionType = .no
        password.backgroundColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 1)
        
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "arrow.left"), style: .plain, target: self, action: #selector(self.backhome))
        
        errormessage3.frame = CGRect(x: screenWidth/10, y: (email.frame.origin.y - 30), width: screenWidth*4/5, height: 50)
        errormessage3.font = UIFont.systemFont(ofSize: 0.045*screenWidth)
        errormessage3.text = "error"
        errormessage3.textColor = .red
        errormessage3.isHidden = true
        
        
        errormessage4.frame = CGRect(x: screenWidth/10, y: (password.frame.origin.y - 30), width: screenWidth*4/5, height: 50)
        errormessage4.font = UIFont.systemFont(ofSize: 0.045*screenWidth)
        errormessage4.text = "error"
        errormessage4.textColor = .red
        errormessage4.isHidden = true
        
        
        
        signin.setTitle("ログイン", for: .normal)
        signin.frame = CGRect(x: screenWidth/9, y: screenHeight/3 + 250 - 40, width: screenWidth*7/9+10, height: 50)
        signin.titleLabel?.font = .systemFont(ofSize: 0.045*screenWidth)
        signin.setTitleColor(mainColor, for: .normal)
        signin.addTarget(self,
                         action: #selector(self.sendButton),
                         for: UIControl.Event.touchUpInside)
        signin.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.9)
        signin.layer.cornerRadius = screenWidth/16
        
        
        
        
        
        view.addSubview(backbutton)
        view.addSubview(signin)
        view.addSubview(errormessage3)
        view.addSubview(password)
        view.addSubview(errormessage4)
        
        
        
        
        
        
        
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        //            outputText.text = inputText.text
        self.view.endEditing(true)
    }
    
    
    @objc func sendButton(_ sender : Any){
        
        errormessage3.isHidden = true
        errormessage4.isHidden = true
        login()
        
    }
    
    
    func showAlertButtonTapped() {
        let alertController = UIAlertController(title: "警告", message: "サインインしてないアカウントは再びログインできなくなります", preferredStyle: .alert)
        let cancelAction = UIAlertAction(title: "Cancel", style: .default) { _ in
            
        }
        let okAction = UIAlertAction(title: "OK", style: .default) { [self] _ in
            Auth.auth().signIn(withEmail: email.text!, password: password.text!) { [self] authResult, error in
                if let error = error as NSError? {
                    self.signInErrAlert(error)
                    return
                }else{
                    self.dismiss(animated: true)
                    parentview.dismiss(animated:true)
                    storyboardclass.dismiss(animated: true)
                    storyboardclass.viewDidLoad()
                }
                
            }
            
        }
        alertController.addAction(cancelAction)
        alertController.addAction(okAction)
        present(alertController, animated: true, completion: nil)
    }
    
    
    
    
    @objc func backhome(_ sender : Any) {
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromLeft
        view.window?.layer.add(transition, forKey: kCATransition)
        self.dismiss(animated: false, completion: nil)
    }
    
    func goNext(){
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "Isverified") as! Isverified
        let navigationController = UINavigationController(rootViewController: viewController)
        viewController.getemail = email.text!
        viewController.getpassword = password.text!
        
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
        
    }
    
//    func gomain() {
//        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//        let viewController = storyBoard.instantiateViewController(withIdentifier: "MainViewController")
//        viewController.modalPresentationStyle = .fullScreen
//        
//        present(viewController, animated: false, completion: nil)
//    }
    
    
//    ここは変更しなければならない
    private func login() {
        if let user = Auth.auth().currentUser, user.isAnonymous {
            showAlertButtonTapped()
        }else{
            Auth.auth().signIn(withEmail: email.text!, password: password.text!) { [self] authResult, error in
                if let error = error as NSError? {
                    self.signInErrAlert(error)
                    return
                }else{
                    self.dismiss(animated: true)
                    parentview.dismiss(animated:true)
                    storyboardclass.dismiss(animated: true)
                    storyboardclass.viewDidLoad()
                }
                
            }
        }
    }
    
    func signInErrAlert(_ error: NSError){
        self.errormessage3.text = ""
        self.errormessage4.text = ""
        //メッセージをエラーの種類によって変える
        if let errCode = AuthErrorCode(rawValue: error.code) {
            switch errCode {
            case .userNotFound:  self.errormessage3.text = "アカウントが見つかりませんでした"
            case .wrongPassword: self.errormessage4.text = "パスワードを確認してください"
            case .userDisabled:  self.errormessage3.text = "アカウントが無効になっています"
            case .invalidEmail:  self.errormessage3.text = "Eメールが無効な形式です"
            case .networkError:  self.errormessage3.text = "ネットワークエラーです"
            default:             self.errormessage3.text = "エラー: \(error.localizedDescription)"
            }
            
            errormessage3.isHidden = false
            errormessage4.isHidden = false
        }
    }
    
    
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    
    
    
    
}



extension UITextField {
    
    func setUnderLine2() {
        //         枠線を非表示にする
        borderStyle = .none
        let border = CALayer()
        //        　下線の太さ
        let width = CGFloat(0.9)
        //        　下線の色
        border.borderColor = UIColor.white.cgColor
        border.frame = CGRect(x: 0, y: self.frame.size.height - width, width:  self.frame.size.width - 10, height: self.frame.size.height)
        border.borderWidth = width
        self.layer.addSublayer(border)
        self.layer.masksToBounds = true
    }
}
