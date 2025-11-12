//
//  sendsuperchat.swift
//  identity
//
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Dispatch
import Kronos

class sendsuperchat: UIViewController {
    
    
    let mainview = UIView()
    var coin = ""
    var uid = ""
    var coinnum = CGFloat()
    var date : Date!
    var posttext = ""
    var release = ""
    var spannum = CGFloat()
    var pricenum = CGFloat()
    let detail = UILabel()
    let detail2 = UILabel()
    let detail3 = UILabel()
    let detail4 = UILabel()
    let detail5 = UILabel()
    let cancelbutton = UIButton()
    let purchasebutton = UIButton()
    let linePath = UIBezierPath()
    let lineLayer = CAShapeLayer()
    let linePath2 = UIBezierPath()
    let lineLayer2 = CAShapeLayer()
    let semaphore = DispatchSemaphore(value: 0)
    var n = 0
    var ActivityIndicator: UIActivityIndicatorView!
    let contentview = UIView()
    var parentviewcontroller : profilechat!
    
    

    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.3)
//        n = 0
        if(!isNumericValue(self.pricenum)){
            self.contentview.isUserInteractionEnabled = false
            self.contentview.isHidden = true
            self.ActivityIndicator.stopAnimating()
            alert()
            return
        }
        self.getcoin()
//        self.getdate()
    }
    
    func isNumericValue(_ value: CGFloat) -> Bool {
        return !value.isNaN && floor(value) == value
    }
    
    
    func allfunc(){
        self.setupwaiting()
        self.setupmainview()
        self.setupcancel()
        self.setpurchasebutton()
//        self.setupdetail()
        self.setupdetail2()
        self.setupdetail3()
        self.setupdetail4()
        self.setupdetail5()
    }
    
    func getcoin(){
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("coin").document("coin").getDocument{ [self] (post , error) in
            
            guard let data = post?.data()
            else {
                self.alert()
                return
            }
            self.coin = "\(data["coin"] as! Int)"
            self.coinnum = data["coin"] as! CGFloat
            self.allfunc()
        }
    }
            
    
    func setupmainview(){
        if(self.pricenum < self.coinnum){
            mainview.frame = CGRect(x: screenWidth/20, y: screenHeight/3, width: screenWidth*18/20, height: screenHeight/4)
        }else{
            mainview.frame = CGRect(x: screenWidth/20, y: screenHeight/3, width: screenWidth*18/20, height: screenHeight/3.7)
        }
        mainview.backgroundColor = .white
        mainview.layer.cornerRadius = screenWidth/100
        self.view.addSubview(mainview)
    }
    
    
    func setupdetail2(){
        detail2.textColor = .black
        detail2.font = UIFont.systemFont(ofSize: screenWidth/25)
        detail2.frame = CGRect(x:0, y:mainview.frame.height/2.8 - screenWidth/25 - 20, width: mainview.frame.width, height: screenWidth/15)
        detail2.text = "スーパーチャットを送る"
        detail2.numberOfLines = 0
        detail2.textAlignment = .center
        detail2.lineBreakMode = .byTruncatingTail
        mainview.addSubview(detail2)
    }
    
    func setupdetail3(){
        detail3.textColor = .black
        detail3.font = UIFont.systemFont(ofSize: screenWidth/35)
        detail3.frame = CGRect(x: mainview.frame.width/10, y: mainview.frame.height/2.8, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
        detail3.text = "保有coin : " + self.coin + "coin"
        detail3.textAlignment = NSTextAlignment.center
        mainview.addSubview(detail3)
    }
    
    func setupdetail4(){
        detail4.textColor = .black
        detail4.font = UIFont.systemFont(ofSize: screenWidth/35)
        detail4.frame = CGRect(x: mainview.frame.width/10, y: mainview.frame.height/2.8 + mainview.frame.height/12, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
        detail4.text = "購入に必要なcoin : "
        + "\(Int(self.pricenum))coin"
        detail4.textAlignment = NSTextAlignment.center
        mainview.addSubview(detail4)
    }
    
    func setupdetail5(){
        detail5.textColor = .red
        detail5.font = UIFont.systemFont(ofSize: screenWidth/35)
        detail5.frame = CGRect(x: mainview.frame.width/10, y: mainview.frame.height/2.8 + mainview.frame.height/12*2, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
        if(self.coinnum >= self.pricenum){
            detail5.text = ""
        }else{
            detail5.text = "※不足coin : " + "\(Int(self.pricenum - self.coinnum))coin"
        }
        detail5.textAlignment = NSTextAlignment.center
        mainview.addSubview(detail5)

    }


    
    func setupcancel(){
        cancelbutton.isEnabled = true
        cancelbutton.frame = CGRect(x: 0, y: mainview.frame.height - screenHeight/16, width: screenWidth*9/20, height: screenHeight/16)
        cancelbutton.setTitle("キャンセル", for: .normal)
        cancelbutton.setTitleColor(.black, for: .normal)
        cancelbutton.addTarget(self,action: #selector(self.cancel(_:)),
                            for: UIControl.Event.touchUpInside)
        cancelbutton.addBorder(width: 0.5, color: .black, position: .top)
        cancelbutton.addBorder(width: 0.5, color: .black, position: .right)
        mainview.addSubview(cancelbutton)
        
    }
    
    func setpurchasebutton(){
        purchasebutton.isEnabled = true
        purchasebutton.frame = CGRect(x: screenWidth*9/20, y: mainview.frame.height - screenHeight/16, width: screenWidth*9/20, height: screenHeight/16)
        purchasebutton.setTitle("購入する", for: .normal)
        purchasebutton.setTitleColor(.black, for: .normal)
        purchasebutton.addTarget(self,action: #selector(self.purchasebycoin(_:)),
                            for: UIControl.Event.touchUpInside)
        purchasebutton.addBorder(width: 0.5, color: .black, position: .top)
        mainview.addSubview(purchasebutton)
    
    }
    
    func setupwaiting(){
        self.ActivityIndicator = UIActivityIndicatorView()
        self.ActivityIndicator.frame = CGRect(x: screenWidth/2 - 25, y: screenHeight/2 - 25, width: 50, height: 50)
        self.ActivityIndicator.color = .white
        self.contentview.addSubview(ActivityIndicator)
        self.contentview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        self.contentview.backgroundColor = UIColor(white: 0, alpha: 0.3)
        self.contentview.isUserInteractionEnabled = false
        self.contentview.isHidden = true
        self.view.addSubview(contentview)
    }
    
    @objc func cancel(_ sender : Any) {
        cancelbutton.isEnabled = false
        
        guard let navigationController = self.navigationController else {
            self.dismiss(animated: false, completion: nil)
            return
        }
        self.navigationController?.isNavigationBarHidden = false
        if (navigationController.popViewController(animated: false) == nil) {
            dismiss(animated: false, completion: nil)
        }
    }

    
    @objc func purchasebycoin(_ sender : Any) {
        purchasebutton.isEnabled = false
        cancelbutton.isEnabled = false
        self.contentview.isUserInteractionEnabled = true
        self.contentview.isHidden = false
        ActivityIndicator.startAnimating()
        self.view.bringSubviewToFront(contentview)
        Clock.sync(completion:  { [self] now, offset in
            if let newdate = now {
                purchasebycoin2(now0: newdate)
        }else {
            self.contentview.isUserInteractionEnabled = false
            self.contentview.isHidden = true
            self.ActivityIndicator.stopAnimating()
            alert()
            return
       }
    })
    }
    
    func purchasebycoin2(now0 : Date){
        var release = ""
        if(self.release == "general"){
            release = "chat"
        }
        if(self.release == "member"){
            release = "comchat"
        }
        var postdata : [String : Any] = [:]
        postdata["superchat"] = true
        postdata["superchatcoin"] = Int(self.pricenum)
        postdata["posttext"] = self.posttext
        postdata["release"] = self.release
        postdata["date"] = Timestamp(date: now0)
        postdata["uid"] = Auth.auth().currentUser!.uid
        postdata["likes"] = 0
        postdata["coin"] = 0
        postdata["canapp"] = "canapp"
        postdata["comment"] = 0
        postdata["interested"] = []
        postdata["type"] = "chat"
        postdata["score"] = 0
        postdata["impression"] = 0
        if(Int(self.coinnum) >= Int(self.pricenum)){
            let db = Firestore.firestore().collection("users").document(self.uid).collection(release).document()
            let db2 = Firestore.firestore().collection("users").document(self.uid).collection("profit").document("profit")
            let db3 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("history").document()
            let db4 = Firestore.firestore().collection("users").document(self.uid).collection("profithistory").document()
            let db5 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("coin").document("coin")

                    Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).firestore.runTransaction({ [self] (transaction, errorPointer) -> Any? in
                        do {
                            let document: DocumentSnapshot = try transaction.getDocument(db5)
                            let document2: DocumentSnapshot = try transaction.getDocument(db2)
                            if !document2.exists,!document.exists {
                                throw NSError(domain: "DocumentError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Document doesn't exists"])
                            }
                            var Postdocument : [String : Any] = [:]
                            var coin = document.data()?["coin"] as! Int
                            var profit = document2.data()?["profit"] as! Int
                            profit = profit + Int(0.90*self.pricenum)
                            coin = coin - Int(self.pricenum)
                            transaction.setData(postdata, forDocument: db, merge: true)

                            transaction.updateData(["coin": coin], forDocument: db5)
                            transaction.setData(["date": Timestamp(date: now0), "coin": -self.pricenum, "content": "スーパーチャットを送信","owneruid":self.uid], forDocument: db3, merge: true)
                            transaction.setData(["content": "スーパーチャットを受け取った", "date": Timestamp(date: now0),"profit":Int(0.90*self.pricenum),"memberuid":Auth.auth().currentUser!.uid], forDocument: db4, merge: true)
                            transaction.updateData(["profit":profit], forDocument: db2)
                                
                        } catch let error as NSError {
                            errorPointer?.pointee = error
                            return nil
                        }
                        return nil
                    }, completion: { [self] (_, error) in
                        if (error as NSError?) != nil {
                            print(error)
                            self.contentview.isUserInteractionEnabled = false
                            self.contentview.isHidden = true
                            self.ActivityIndicator.stopAnimating()
                            alert()
                            return
                        }else{
                            self.contentview.isUserInteractionEnabled = false
                            self.contentview.isHidden = true
                            self.ActivityIndicator.stopAnimating()
                            commonpopdown.intext.text = "スーパーチャットが送られました"
                            commonpopdown.popdown()
                            addpostnum()
                            parentviewcontroller.moredata2()
                            if(parentviewcontroller.firstDocumentSnapshot == nil){
                                parentviewcontroller.postdatafromfirebase()
                            }
                            parentviewcontroller.a3posttext.text = ""
                            parentviewcontroller.superchatfield.text = ""
                            parentviewcontroller.maintableview.reloadData()
                            self.navigationController?.isNavigationBarHidden = false
                            if (navigationController?.popViewController(animated: false) == nil) {
                                dismiss(animated: false, completion: nil)
                            }
                        }
                    })

               
            
        }else{
            alert(string1: "coinが足りません", string2: "coinを購入して下さい")
        }
    }
    
    func addpostnum() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("User not logged in")
            return
        }

        let userDocRef = Firestore.firestore().collection("users").document(preUID)

        userDocRef.getDocument { [self] (document: DocumentSnapshot?, error: Error?) in
            if let error = error {
                print("Error getting document: \(error)")
                return
            }

            guard let document = document, document.exists else {
                return
            }

            // ドキュメントが存在する場合
            var updateData: [String: Any] = [:]
            if release == "member"{
                if let memberchatnum = document.data()?["memberchatnum"] as? Int {
                    updateData["memberchatnum"] = memberchatnum + 1
                } else {
                    updateData["memberchatnum"] = 1
                }
            }else{
                if let publicchatnum = document.data()?["publicchatnum"] as? Int {
                    updateData["publicchatnum"] = publicchatnum + 1
                } else {
                    updateData["publicchatnum"] = 1
                }
            }
            

            // データを更新
            userDocRef.updateData(updateData) { error in
                if let error = error {
                    print("Error updating document: \(error)")
                } else {
                    print("Document successfully updated")
                }
            }
        }
    }
    
    func alert(string1 : String = "データの取得に失敗しました", string2: String = "時間を空けてからもう一度お試し下さい" ){
        let alert = UIAlertController(title: "\(string1)", message: "\(string2)", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) {[self] (action) in
            if(string1 == "データの取得に失敗しました"){
            }else{
                let storyBoard = UIStoryboard(name: "Main", bundle: nil)
                let viewController = storyBoard.instantiateViewController(withIdentifier: "CoinViewController") as! CoinViewController
                if let sheet = viewController.sheetPresentationController {
                    sheet.detents = [.large()]
                    sheet.preferredCornerRadius = 40.0
                    sheet.prefersGrabberVisible = true
                }
                viewController.presentationController?.delegate = self
                present(viewController, animated: true, completion: nil)
            }
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }

}


extension sendsuperchat: UIAdaptivePresentationControllerDelegate {
  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
//      n = 0
      self.getcoin()
//      self.getdate()
  }
}


