//
//  deleteacount.swift
//  identity
//
//  Created by 森脇悠太 on 2023/11/09.
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore

class deleteacount: UIViewController {
    
    let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
    let profilebutton = UIButton()
    let profilename = UILabel()
    let imagesize = screenWidth/8
    


    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupprofilebutton()
        self.setupprofilename()
        setupdetail()
        setupdetail2()
        delete()
        if commonprofileimagepath != ""{
            self.setupfirebaseimage()
        }
        title = "アカウント削除"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        self.view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
    }
    
    
    func setupfirebaseimage(){
        self.profilebutton.setImage(commonprofileimage, for: .normal)
        self.profilebutton.imageView?.contentMode = .scaleAspectFit
        self.profilebutton.contentHorizontalAlignment = .fill
        self.profilebutton.contentVerticalAlignment = .fill
        self.profilebutton.layer.cornerRadius = CGFloat(self.imagesize / 2)
        self.profilebutton.clipsToBounds = true
        self.personimage.removeFromSuperview()
    }
    
    func setupprofilebutton(){
        self.personimage.frame = CGRect(x: 0, y: 0, width: self.imagesize - 5, height: self.imagesize - 5)
        self.personimage.center = CGPoint(x:self.imagesize/2, y:self.imagesize/2)
        self.profilebutton.addSubview(personimage)
        self.profilebutton.frame = CGRect(x: 15, y: screenWidth/15 + screenWidth/5, width: self.imagesize, height: self.imagesize)
        self.profilebutton.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
        self.profilebutton.tintColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
        self.profilebutton.layer.borderColor = UIColor(red: 1, green: 1, blue: 1, alpha:
                                                    0.7).cgColor
        self.profilebutton.layer.cornerRadius = CGFloat(self.imagesize / 2)
        self.view.addSubview(self.profilebutton)
    }
    
    func setupprofilename(){
        self.profilename.frame = CGRect(x: screenWidth/4.5, y: screenWidth/10 + screenWidth/5, width: screenWidth/1.8, height: 20)
        self.profilename.text = commonprofileusername
        self.profilename.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
        self.profilename.font = self.profilename.font.withSize(0.05*screenWidth)
        self.view.addSubview(self.profilename)
    }
    
    func setupdetail(){
        let detail = UILabel()
        detail.frame = CGRect(x: 15, y: screenWidth/15 + screenWidth/5 + 75, width: screenWidth - 30, height: 20)
        detail.textColor = .white
        detail.font = UIFont.systemFont(ofSize: screenWidth/25)
        detail.text = "アカウントの削除"
        self.view.addSubview(detail)
    }
    
    func setupdetail2(){
        let detail = UILabel()
        detail.frame = CGRect(x: 15, y: screenWidth/15 + screenWidth/5 + 90, width: screenWidth - 30, height: 20)
        detail.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
        detail.numberOfLines = 0
        detail.text = "アカウントが削除された場合、プロフィールが参照できなくなり、検索欄、登録欄からも表示されなくなります。他のアカウントへのチャットなども表示されなくなり、再びログインすることができなくなります。現在保有しているcoinのデータは全て消え再び使用することは出来なくなります。また、同様に売上のデータも全て消え、その売上に対する銀行振替もできなくなります。"
        detail.sizeToFit()
        detail.font = UIFont.systemFont(ofSize: screenWidth/28)
        self.view.addSubview(detail)
    }
    
    func delete(){
        let delete = UIButton()
        delete.frame = CGRect(x: 100, y: screenHeight - 100, width: screenWidth - 200, height: 50)
        delete.setTitle("アカウント削除", for: .normal)
        delete.setTitleColor(.red, for: .normal)
        delete.addTarget(self,action: #selector(goNext),
                            for: UIControl.Event.touchUpInside)
        self.view.addSubview(delete)
    }
    
    @objc func backhome(_ sender : Any) {
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromLeft
        view.window?.layer.add(transition, forKey: kCATransition)
        self.dismiss(animated: false, completion: nil)
    }
    
    @objc func goNext(){
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "deleteacount2") as! deleteacount2
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
    }
    
    

}

class deleteacount2: UIViewController, UITextFieldDelegate {

    
    let password = UITextField()
    var ActivityIndicator = UIActivityIndicatorView()
    let contentview = UIView()
    let verifiedview = EmailVerifiedViewController()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(verifiedview.view)

        title = "アカウント削除の確認"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        self.view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapped(_:)))
        self.view.addGestureRecognizer(tapGesture)

        
        
        self.setupdetail()
        self.setpassword()
        self.delete()
        self.setupload()
    }
    
    func setupdetail(){
        let detail = UILabel()
        detail.frame = CGRect(x: 15, y: screenWidth/15 + screenWidth/5 + 35, width: screenWidth - 30, height: 20)
        detail.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
        detail.font = UIFont.systemFont(ofSize: screenWidth/25)
        detail.numberOfLines = 0
        detail.text = "アカウント削除を完了するにはアカウントに登録されたパスワードを入力してください。"
        detail.sizeToFit()
        self.view.addSubview(detail)
    }
    
    func setpassword(){
        password.layer.borderColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9).cgColor
        password.frame = CGRect(x: 30, y: 0, width: screenWidth - 45, height: 40)
        password.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
        password.font = UIFont.systemFont(ofSize: screenWidth/25)
        password.placeholder = "パスワード"
        password.returnKeyType = .done
        password.delegate = self
        password.isSecureTextEntry = true
        password.keyboardType = .alphabet
        
        let contentview = UIView()
        contentview.frame = CGRect(x: -15, y: screenWidth/15 + screenWidth/5 + 90, width: screenWidth + 30, height: 40)
        contentview.layer.borderColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.6).cgColor
        contentview.layer.borderWidth = 0.4
        contentview.addSubview(password)
        self.view.addSubview(contentview)
    }
    
    func delete(){
        let delete = UIButton()
        delete.frame = CGRect(x: 100, y: screenHeight - 100, width: screenWidth - 200, height: 50)
        delete.setTitle("アカウント削除", for: .normal)
        delete.setTitleColor(.red, for: .normal)
        delete.addTarget(self,action: #selector(alert0),
                            for: UIControl.Event.touchUpInside)
        self.view.addSubview(delete)
    }
    
    func setupload(){
        contentview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        self.ActivityIndicator = UIActivityIndicatorView()
        self.ActivityIndicator.frame = CGRect(x: screenWidth/2 - 25, y: screenHeight/2 - 25, width: 50, height: 50)
        self.ActivityIndicator.color = .white
        self.contentview.backgroundColor = UIColor(white: 0, alpha: 0.1)
        self.contentview.addSubview(ActivityIndicator)
        self.view.addSubview(contentview)
        self.contentview.isHidden = true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField, reason: UITextField.DidEndEditingReason) {
        if let text = password.text{
            if(text.count > 50){
                password.text = String(text.prefix(50))
            }
        }
    }
    
    
    
    func deletealldata(){
        ActivityIndicator.startAnimating()
        contentview.isHidden = false
        if let leftBarButtonItem = navigationItem.leftBarButtonItem {
            leftBarButtonItem.isEnabled = false
        }
        let semaphore  = DispatchSemaphore(value: 0)
        var n = 0
        Firestore.firestore().runTransaction({ [self] (transaction, errorPointer) -> Any? in
                        do {
                            
                            let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid)
                            let db2 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("coin").document("coin")
                            let db3 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("profit").document("profit")
                            let db4 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("EULA").document("EULA")
                            transaction.deleteDocument(db)
                            transaction.deleteDocument(db2)
                            transaction.deleteDocument(db3)
                            transaction.deleteDocument(db4)
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("chat").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    print("0")
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("composts").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("3")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("movie").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("15")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("commovie").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("16")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("works").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("17")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("comworks").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("18")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("4")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follower").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("5")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("history").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("6")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("profithistory").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("7")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("requesthistory").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("8")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("member").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("9")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("block").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("10")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("posts").getDocuments() {(querySnapshot, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in querySnapshot!.documents {
                                        transaction.deleteDocument(document.reference)
                                    }
                                    n += 1
                                    print("11")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                            }
                            
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").getDocuments { (documents, err) in
//                                print(documents!.documents[0].documentID,err)
                                if err != nil {
                                    n += 1
                                    print("12")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    var i = 0
                                    if(documents!.documents.count == 0){
                                        n += 1
                                        print("12")
                                        if(n == 18){
                                            semaphore.signal()
                                        }
                                    }
                                    for document in documents!.documents {
                                        i += 1
                                        Firestore.firestore().collection("users").document(document.documentID).collection("chat").whereField("uid", isEqualTo : Auth.auth().currentUser!.uid).getDocuments() {(querySnapshot, err) in
                                            if err != nil {
                                                if(documents!.documents.count == i){
                                                    n += 1
                                                    print("12")
                                                    if(n == 18){
                                                        semaphore.signal()
                                                    }
                                                }
                                            } else {
                                                for document0 in querySnapshot!.documents {
                                                    transaction.deleteDocument(document0.reference)
                                                }
                                                if(documents!.documents.count == i){
                                                    n += 1
                                                    print("12")
                                                    if(n == 18){
                                                        semaphore.signal()
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                                
                     
                            }
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("member").getDocuments() { (documents, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in documents!.documents {
                                        let db = Firestore.firestore().collection("users").document(document.documentID).collection("owner").document(Auth.auth().currentUser!.uid)
                                        transaction.deleteDocument(db)
                                    }
                                    n += 1
                                    print("13")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                                
                     
                            }
                            
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follower").getDocuments() {  (documents, err) in
                                if let err = err {
                                    n += 1
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                } else {
                                    for document in documents!.documents {
                                        let db = Firestore.firestore().collection("users").document(document.documentID).collection("follow").document(Auth.auth().currentUser!.uid)
                                        transaction.deleteDocument(db)
                                    }
                                    n += 1
                                    print("14")
                                    if(n == 18){
                                        semaphore.signal()
                                    }
                                }
                                
                     
                            }
                            semaphore.wait()
                            print(n)
                        } catch let error as NSError {
                            
                            errorPointer?.pointee = error
                            return nil
                        }
                        return nil
                    }, completion: { [self] (_, error) in
                        
                    
                    if let leftBarButtonItem = navigationItem.leftBarButtonItem {
                        leftBarButtonItem.isEnabled = true
                    }
                        if (error as NSError?) != nil {
                            print("ダメでした")
                            ActivityIndicator.stopAnimating()
                            contentview.isHidden = true
                            alert2()
                            return
                        }else{
                            print("いけました")
                            deleteacount()
                        }
                    })
    }

    
    func deleteacount(){
            

            // フルスクリーンで画面遷移
        if let navigationController = self.navigationController {
            // 最初の階層に戻る
            storyboardclass.dismiss(animated: true)
            let user = Auth.auth().currentUser

            user?.delete { [self] error in
                ActivityIndicator.stopAnimating()
                contentview.isHidden = true
                storyboardclass.viewDidLoad()
              if let error = error {
              } else {
              }
            }
        }
        


        
    }
    
    @objc func alert0(){
        if(Auth.auth().currentUser?.isAnonymous == true){
            verifiedview.view.isHidden = false
            verifiedview.onlyEmailVerified()
        }else{
            let alert = UIAlertController(title: "アラート", message: "本当にアカウントを削除しますか？", preferredStyle: .alert)
            let ok = UIAlertAction(title: "OK", style: .default){ [self] (action) in
                if var password = self.password.text{
                    if(password.count > 50){
                        password = String(password.prefix(50))
                    }
                    let credential = EmailAuthProvider.credential(withEmail: (Auth.auth().currentUser?.email)!, password: password)
                    Auth.auth().currentUser?.reauthenticate(with: credential) { [self] (authResult, error) in
                        if let error = error {
                            alert1()
                            return
                        } else {
                            self.deletealldata()
                        }
                    }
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
    
    func alert1(){
        let alert = UIAlertController(title: "アラート", message: "パスワードが違います", preferredStyle: .alert)
        let ok = UIAlertAction(title: "OK", style: .default){ (action) in
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    func alert2(){
        let alert = UIAlertController(title: "アラート", message: "削除ができませんでした。時間を空けてもう一度お試しください。", preferredStyle: .alert)
        let ok = UIAlertAction(title: "OK", style: .default){ (action) in
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    @objc  func tapped(_ sender : UITapGestureRecognizer) {
        password.endEditing(true)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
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
