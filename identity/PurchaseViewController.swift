//
//  purchaseViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2023/08/18.
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Dispatch
import Kronos

class PurchaseViewController: UIViewController {
    
    
    let mainview = UIView()
    var coin = ""
    var coinnum = CGFloat()
    var preuidname = ""
    var date : Date!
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
    
    
    

    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.3)
//        n = 0
        self.getcoin()
//        self.getdate()
    }
    
//    override func viewWillAppear(_ animated: Bool) {
//        n = 0
//        getcoin()
//        getdate()
//    }
    
    func allfunc(){
        self.setupwaiting()
        self.setupmainview()
        self.setupcancel()
        self.setpurchasebutton()
        self.setupdetail()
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
            
//    func getdate(){
//        Clock.sync(completion:  { [self] now, offset in
//            if let now0 = now{
//                self.date = now0
//            }else{
//                self.alert()
//            }
//        })
//            let docRef = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(preUID)
//
//            docRef.getDocument { [self] (document, error) in
//                if let document = document, document.exists {
//                    let timestamp = document["date"] as! Timestamp
//                    self.date = timestamp.dateValue()
//                    n = n + 1
//                    if(n == 2){
//                        allfunc()
//                    }
//
//                } else {
//                    n = n + 1
//                    if(n == 2){
//                        allfunc()
//                    }
//                    return
//                }
//            }
//    }
    
    func setupmainview(){
        if(self.coinnum >= self.pricenum){
            mainview.frame = CGRect(x: screenWidth/20, y: screenHeight/3, width: screenWidth*18/20, height: screenHeight/4.2)
        }else{
            mainview.frame = CGRect(x: screenWidth/20, y: screenHeight/3, width: screenWidth*18/20, height: screenHeight/3.5)
        }
        mainview.backgroundColor = .white
        mainview.layer.cornerRadius = screenWidth/100
        self.view.addSubview(mainview)
    }
    
    func setupdetail(){
        var sub1 = String(self.preuidname.prefix(14))
        if (self.preuidname.count > 14){
            sub1 = sub1 + "..."
        }
        detail.font = UIFont.systemFont(ofSize: screenWidth/30)
        detail.textColor = .black
        detail.text = sub1 + "の会員登録"
        detail.textAlignment = NSTextAlignment.center
        detail.frame = CGRect(x: mainview.frame.width/10, y: mainview.frame.height/8, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
        mainview.addSubview(detail)

    }
    
    func setupdetail2(){
        detail2.textColor = .black
        detail2.font = UIFont.systemFont(ofSize: screenWidth/30)
        detail2.frame = CGRect(x: mainview.frame.width/10, y: mainview.frame.height/8 + mainview.frame.height/12, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
        detail2.text = "購入内容 : Tier1(\(Int(self.spannum))"  +  "ヶ月分)"
        detail2.textAlignment = NSTextAlignment.center
        mainview.addSubview(detail2)
    }
    
    func setupdetail3(){
        detail3.textColor = .black
        detail3.font = UIFont.systemFont(ofSize: screenWidth/35)
        detail3.frame = CGRect(x: mainview.frame.width/10, y: mainview.frame.height/2.3, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
        detail3.text = "保有coin : " + self.coin + "coin"
        detail3.textAlignment = NSTextAlignment.center
        mainview.addSubview(detail3)
    }
    
    func setupdetail4(){
        detail4.textColor = .black
        detail4.font = UIFont.systemFont(ofSize: screenWidth/35)
        detail4.frame = CGRect(x: mainview.frame.width/10, y: mainview.frame.height/2.3 + mainview.frame.height/12, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
        detail4.text = "購入に必要なcoin : "
        + "\(Int(self.pricenum))coin"
        detail4.textAlignment = NSTextAlignment.center
        mainview.addSubview(detail4)
    }
    
    func setupdetail5(){
        detail5.textColor = .red
        detail5.font = UIFont.systemFont(ofSize: screenWidth/35)
        detail5.frame = CGRect(x: mainview.frame.width/10, y: mainview.frame.height/2.3 + mainview.frame.height/12*2, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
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
        cancelbutton.frame = CGRect(x: 0, y: mainview.frame.height*3/4, width: screenWidth*9/20, height: mainview.frame.height/4)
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
        purchasebutton.frame = CGRect(x: screenWidth*9/20, y: mainview.frame.height*3/4, width: screenWidth*9/20, height: mainview.frame.height/4)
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
        dismiss(animated: true, completion: nil)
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
        if(Int(self.coinnum) >= Int(self.pricenum)){
                    let db0 = Firestore.firestore().collection("users").document(preUID)
                    let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(preUID)
                    let db2 = Firestore.firestore().collection("users").document(preUID).collection("member").document("member")
                    let db3 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("coin").document("coin")
                    let db4 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("history").document()
                    let db5 = Firestore.firestore().collection("users").document(preUID).collection("profithistory").document()
                    let db6 = Firestore.firestore().collection("users").document(preUID).collection("profit").document("profit")
                    let db7 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document("follow")
                    let db8 = Firestore.firestore().collection("users").document(preUID).collection("follower").document("follower")
          
                    Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).firestore.runTransaction({ [self] (transaction, errorPointer) -> Any? in
                        do {

                            let document0: DocumentSnapshot = try transaction.getDocument(db0)
                            let document: DocumentSnapshot = try transaction.getDocument(db)
                            let document2: DocumentSnapshot = try transaction.getDocument(db6)
                            
                            var firstdate : Date!
                            if(document.exists){
                                if(document.data()?.keys.contains("firstdate") == true){
                                    let timestamp2 = document.data()?["firstdate"] as! Timestamp
                                    firstdate = timestamp2.dateValue()
                                }else{
                                    firstdate = now0
                                }
                                let timestamp = document.data()?["date"] as! Timestamp
                                self.date = timestamp.dateValue()
                                if self.date > now0 {
                                    self.date = self.date + 60*60*24*31*spannum
                                } else {
                                    self.date = now0 + 60*60*24*31*spannum
                                    firstdate = now0
                                }
                            } else {
                                self.date = now0 + 60*60*24*31*spannum
                                firstdate = now0
                            }

                            var profit = document2.data()?["profit"] as! Int
                            profit = profit + Int(0.9*self.pricenum)
                            let newcoin = self.coinnum - self.pricenum
                            transaction.setData(["uid": preUID,"firstdate":Timestamp(date: firstdate),"subscription":false, "date":Timestamp(date: self.date)], forDocument: db)
                            transaction.setData([Auth.auth().currentUser!.uid: true], forDocument: db2, merge: true)
                            transaction.updateData(["coin": newcoin], forDocument: db3)
                            transaction.setData(["date": Timestamp(date: now0), "coin": -self.pricenum, "content": "\(preuidname)の会員、Tier1(\(Int(self.spannum))ヶ月分)を購入"], forDocument: db4, merge: true)
                            transaction.setData(["content": "\(commonprofileusername )が会員、Tier1(\(Int(self.spannum))ヶ月分購入)", "date": Timestamp(date: now0),"profit":0.90*self.pricenum], forDocument: db5, merge: true)
                            transaction.setData(["profit":profit], forDocument: db6, merge: true)
                            transaction.setData([preUID : true], forDocument: db7, merge: true)
                            transaction.setData([Auth.auth().currentUser!.uid : true], forDocument: db8, merge: true)
                                
                        } catch let error as NSError {
//                            self.contentview.isUserInteractionEnabled = false
//                            self.contentview.isHidden = true
//                            self.ActivityIndicator.stopAnimating()
                            errorPointer?.pointee = error
                            return nil
                        }
                        return nil
                    }, completion: { [self] (_, error) in
                        if (error as NSError?) != nil {
                            self.contentview.isUserInteractionEnabled = false
                            self.contentview.isHidden = true
                            self.ActivityIndicator.stopAnimating()
                            print(error)
                            alert()
                            return
                        }else{
                            self.contentview.isUserInteractionEnabled = false
                            self.contentview.isHidden = true
                            self.ActivityIndicator.stopAnimating()
                            commonpopdown.intext.text = "会員期間が購入されました"
                            self.presentingViewController?.dismiss(animated: true){
                                commonpopdown.popdown()
                            }
                            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document("follow").getDocument { [self] (document, error) in
                            let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document("follow")
                            let db2 = Firestore.firestore().collection("users").document(preUID).collection("follower").document("follower")
                                if let document = document, document.exists {
                                    db.updateData([preUID : true])
                                    db2.updateData([Auth.auth().currentUser!.uid : true])
                                }else{
                                    db.setData([preUID : true])
                                    db2.setData([Auth.auth().currentUser!.uid : true])
                                }
                        
                            }
                        }
                    })

               
            
        }else{
            alert(string1: "coinが足りません", string2: "coinを購入して下さい")
        }
    }
    
    func alert(string1 : String = "データの取得に失敗しました", string2: String = "時間を空けてからもう一度お試し下さい" ){
        let alert = UIAlertController(title: "\(string1)", message: "\(string2)", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) {[self] (action) in
            if(string1 == "データの取得に失敗しました"){
                dismiss(animated: true)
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


extension PurchaseViewController: UIAdaptivePresentationControllerDelegate {
  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
//      n = 0
      self.getcoin()
//      self.getdate()
  }
}



enum BorderPosition {
    case top, left, right, bottom
}

extension UIButton {

    /// viewに枠線を表示する
    /// - Parameters:
    ///   - width: 太さ
    ///   - color: 色
    ///   - position: 場所
    func addBorder(width: CGFloat, color: UIColor, position: BorderPosition) {
        let border = CALayer()

        switch position {
        case .top:
            border.frame = CGRect(x: 0, y: 0, width: self.frame.width, height: width)
            border.backgroundColor = color.cgColor
            self.layer.addSublayer(border)
        case .left:
            border.frame = CGRect(x: 0, y: 0, width: width, height: self.frame.height)
            border.backgroundColor = color.cgColor
            self.layer.addSublayer(border)
        case .right:
            border.frame = CGRect(x: self.frame.width - width, y: 0, width: width, height: self.frame.height)
            border.backgroundColor = color.cgColor
            self.layer.addSublayer(border)
        case .bottom:
            border.frame = CGRect(x: 0, y: self.frame.height - width, width: self.frame.width, height: width)
            border.backgroundColor = color.cgColor
            self.layer.addSublayer(border)
        }
    }
}
