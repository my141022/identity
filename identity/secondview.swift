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

var errorcheck = 0



class Secondview: UIViewController, UITextFieldDelegate{
    
    let errormessage = UILabel()
    let errormessage2 = UILabel()
    let backbutton = UIButton()
    let email = UITextField()
    let password = UITextField()
    let signin = UIButton()
    var dissemail = ""
    var disspassword = ""
    let mainlabel = UILabel()
    let login = UIButton()
    let bottomlabel = UILabel()

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        
        self.view.backgroundColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 1)
        
        mainlabel.frame = CGRect(x: screenWidth/7, y: screenHeight/5 - 20, width: screenWidth*5/7+10, height: 100)
        mainlabel.text = "Sign In"
        mainlabel.textAlignment = .center
        mainlabel.textColor = UIColor(white: 1, alpha: 1)
        mainlabel.numberOfLines = 0
        mainlabel.font = mainlabel.font.withSize(0.08*screenWidth)
        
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
            attributes: [NSAttributedString.Key.foregroundColor:  UIColor(white: 1, alpha: 0.45)]
        )
        password.keyboardType = .alphabet
        password.borderStyle = .roundedRect
        password.returnKeyType = .done
        self.view.addSubview(email)
        password.delegate = self
        password.textColor = .white
        password.isSecureTextEntry = true
        password.setUnderLine()
        password.autocorrectionType = .no
        
        
        password.backgroundColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 1)
        
        signin.setTitle("アカウント作成", for: .normal)
        signin.frame = CGRect(x: screenWidth/9, y: screenHeight/3 + 250 - 40, width: screenWidth*7/9+10, height: 50)
        signin.titleLabel?.font = .systemFont(ofSize: 0.045*screenWidth)
        signin.setTitleColor(mainColor, for: .normal)
        signin.addTarget(self,
                         action: #selector(self.sendButton),
                         for: UIControl.Event.touchUpInside)
        signin.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.9)
        signin.layer.cornerRadius = screenWidth/16
        
        let undercreateaccount = signin.frame.height + signin.frame.origin.y + 15
        bottomlabel.frame = CGRect(x: screenWidth/17, y: undercreateaccount, width: screenWidth*5/7, height: screenHeight/7)
        bottomlabel.text = "既にアカウントをお持ちの方は"
        bottomlabel.numberOfLines = 0
        bottomlabel.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        bottomlabel.font = bottomlabel.font.withSize(0.04*screenWidth)
        bottomlabel.sizeToFit()
        
        login.setTitle("ログイン", for: .normal)
        login.setTitleColor(UIColor.systemBlue, for: .normal)
        login.titleLabel?.textAlignment = .left
        login.frame = CGRect(x: bottomlabel.frame.width + bottomlabel.frame.origin.x, y: undercreateaccount, width: screenWidth/2, height: bottomlabel.frame.height)
        login.titleLabel?.font = .systemFont(ofSize: 0.04*screenWidth)
        login.addTarget(self,
                        action: #selector(self.gologin(_:)),
                        for: UIControl.Event.touchUpInside)
        login.sizeToFit()
        login.frame = CGRect(x: login.frame.origin.x, y: login.frame.origin.y + (bottomlabel.frame.height - login.frame.height)/2, width: login.frame.width, height: login.frame.height)

        
        
        errormessage.frame = CGRect(x: screenWidth/10, y: (email.frame.origin.y - 30), width: screenWidth*4/5, height: 50)
        errormessage.font = UIFont.systemFont(ofSize: 0.045*screenWidth)
        errormessage.text = "error"
        errormessage.textColor = .red
        errormessage.isHidden = true
        
        
        errormessage2.frame = CGRect(x: screenWidth/10, y: (password.frame.origin.y - 30), width: screenWidth*4/5, height: 50)
        errormessage2.font = UIFont.systemFont(ofSize: 0.045*screenWidth)
        errormessage2.text = "error"
        errormessage2.textColor = .red
        errormessage2.isHidden = true
        
        
        
        view.addSubview(mainlabel)
        view.addSubview(bottomlabel)
        view.addSubview(login)
        view.addSubview(backbutton)
        view.addSubview(signin)
        view.addSubview(errormessage)
        view.addSubview(password)
        view.addSubview(errormessage2)
        
        
    }
    
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
           textField.resignFirstResponder()
           return true
    }
    
    func signInErrAlert(_ error: NSError){
        self.errormessage.text = ""
        self.errormessage2.text = ""
        //メッセージをエラーの種類によって変える
        if let errCode = AuthErrorCode(rawValue: error.code) {
            switch errCode {
            case .userNotFound:   errormessage.text = "アカウントが見つかりませんでした"
            case .wrongPassword:  errormessage2.text = "パスワードを確認してください"
            case .userDisabled:   errormessage.text = "アカウントが無効になっています"
            case .invalidEmail:   errormessage.text = "Eメールが無効な形式です"
            case .networkError:   errormessage.text = "ネットワークエラーです"
            default:              errormessage.text = "エラー: \(error.localizedDescription)"
            }
            
            errormessage.isHidden = false
            errormessage2.isHidden = false
        }
    }
    
    
    @objc func sendButton(_ sender : Any){
        signin.isUserInteractionEnabled = false
        var er = ""
        errormessage.isHidden = true
        errormessage2.isHidden = true
        
        if email.text == ""{
            errormessage.isHidden = false
            errormessage.text = "メールアドレスを入力してください"
            signin.isUserInteractionEnabled = true
            return
        }else if email.text?.contains("@") == false{
            errormessage.isHidden = false
            errormessage.text = "正しいメールアドレスを入力してください"
            signin.isUserInteractionEnabled = true
            return
        }
        if password.text == "" {
            errormessage2.isHidden = false
            errormessage2.text = "パスワードを入力してください"
            signin.isUserInteractionEnabled = true
            return
        }else if password.text!.count < 6{
            errormessage2.isHidden = false
            errormessage2.text = "パスワードは6文字以上にしてください"
            signin.isUserInteractionEnabled = true
            return
        }
        
        if let user = Auth.auth().currentUser, user.isAnonymous {//匿名アカウント
            let credential = EmailAuthProvider.credential(withEmail: email.text!, password: password.text!)
            user.link(with: credential) { [self] result, error in
                let user = result?.user
                if error != nil{
                    let errorString = error!.localizedDescription
                    if errorString == "The email address is already in use by another account."{
                        er = "このメールアドレスは既に使用されています"
                    }else{
                        er = "入力を確認してください"
                    }
                    self.errormessage.isHidden = false
                    self.errormessage.text = er
                    signin.isUserInteractionEnabled = true
                    return
                }else{
                    self.goNext()
                    signin.isUserInteractionEnabled = true
                }
            }
        }else{
            if let user = Auth.auth().currentUser{
                if(user.isEmailVerified == true){
                    self.dismiss(animated: true, completion: nil)
                    storyboardclass.viewDidLoad()
                    signin.isUserInteractionEnabled = true
                }else{
                    if(user.email == email.text!){
                        Auth.auth().signIn(withEmail: email.text!, password: password.text!) { [self] authResult, error in
                            if let error = error as NSError? {
                                self.signInErrAlert(error)
                                signin.isUserInteractionEnabled = true
                                return
                            }else{
                                if(Auth.auth().currentUser?.isEmailVerified == true){
                                    self.dismiss(animated: true, completion: nil)
                                    storyboardclass.viewDidLoad()
                                    signin.isUserInteractionEnabled = true
                                    return
                                }else{
                                    self.goNext()
                                    signin.isUserInteractionEnabled = true
                                }
                            }
                            
                        }
                    }else{
                        er = "メールアドレス承認を行うため、現在登録済みのメールアドレスを入力してください"
                        self.errormessage.isHidden = false
                        self.errormessage.text = er
                        signin.isUserInteractionEnabled = true
                        return
                    }
                }
            }
            
        }
    }
    
    
    
    
    @objc func backhome() {
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromTop
        view.window?.layer.add(transition, forKey: kCATransition)
        self.dismiss(animated: false, completion: nil)
    }
    
    func goNext(){
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "Isverified") as! Isverified
        let navigationController = UINavigationController(rootViewController: viewController)
        viewController.getemail = email.text!
        viewController.getpassword = password.text!
        viewController.parentview = self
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
        let viewController = storyBoard.instantiateViewController(withIdentifier: "loginview") as! loginview
        let navigationController = UINavigationController(rootViewController: viewController)
        viewController.parentview = self
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
    }
    
    
//    func gomain() {
//        
//        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//        let viewController = storyBoard.instantiateViewController(withIdentifier: "MainViewController")
//        viewController.modalPresentationStyle = .fullScreen
//        present(viewController, animated: false, completion: nil)
//        
//    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
//        Auth.auth().signIn(withEmail: email.text!, password: password.text!) { authResult, error in
//            if let error = error as NSError? {
//                return
//            }
//            if let user = authResult?.user {
//                if user.isEmailVerified {
//                    self.gomain()
//                } else {
//                    self.goNext()
//                }
//            }
//        }
    }
    
}



extension UITextField {
    
    func setUnderLine() {
        //         枠線を非表示にする
        borderStyle = .none
        let border = CALayer()
        //        　下線の太さ
        let width = CGFloat(0.9)
        //        　下線の色
        border.borderColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9).cgColor
        border.frame = CGRect(x: 0, y: self.frame.size.height - width, width:  self.frame.size.width - 10, height: self.frame.size.height)
        border.borderWidth = width
        self.layer.addSublayer(border)
        self.layer.masksToBounds = true
    }
}



