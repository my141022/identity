//
//  PurchaseWork.swift
//  identity
//
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Dispatch
import Kronos

class PurchaseWork: UIViewController {
    
    
    let mainview = UIView()
    var purchasedocumentid = ""
    var coin = ""
    var coinnum = CGFloat()
    var uid = ""
    var thumbnailimage = UIImage()
    var date : Date!
    var posttext = ""
    var release = ""
    var thumbnailurl = ""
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
    var parentviewcontroller : UIViewController!
    var index : IndexPath!
    var from = ""
    var postdocument : QueryDocumentSnapshot!
    
    

    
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
            
    
    func setupmainview(){
        if(self.coinnum >= self.pricenum){
            mainview.frame = CGRect(x: screenWidth/20, y: screenHeight/3, width: screenWidth*18/20, height: screenHeight/2.3)
        }else{
            mainview.frame = CGRect(x: screenWidth/20, y: screenHeight/3, width: screenWidth*18/20, height: screenHeight/2.3)
        }
        mainview.backgroundColor = .white
        mainview.layer.cornerRadius = screenWidth/100
        self.view.addSubview(mainview)
    }
    
    func setupdetail(){
        let imageView = UIImageView(frame: CGRect(x:mainview.frame.width/15, y: mainview.frame.width/15, width: mainview.frame.width/2.5, height: mainview.frame.width/2.5*4/3))
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 10
        imageView.image = thumbnailimage
        mainview.addSubview(imageView)

    }
    
    func setupdetail2(){
        detail2.textColor = .black
        detail2.font = UIFont.systemFont(ofSize: screenWidth/30)
        detail2.frame = CGRect(x:mainview.frame.width/7.5 + mainview.frame.width/2.5, y:mainview.frame.width/15, width: mainview.frame.width/2.5, height: mainview.frame.width/2.5*4/3)
        detail2.text = posttext
        detail2.numberOfLines = 0
        detail2.lineBreakMode = .byTruncatingTail
        mainview.addSubview(detail2)
    }
    
    func setupdetail3(){
        detail3.textColor = .black
        detail3.font = UIFont.systemFont(ofSize: screenWidth/35)
        detail3.frame = CGRect(x: mainview.frame.width/10, y: mainview.frame.width/15 + mainview.frame.width/2.5*4/3 + 10, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
        detail3.text = "保有coin : " + self.coin + "coin"
        detail3.textAlignment = NSTextAlignment.center
        mainview.addSubview(detail3)
    }
    
    func setupdetail4(){
        detail4.textColor = .black
        detail4.font = UIFont.systemFont(ofSize: screenWidth/35)
        detail4.frame = CGRect(x: mainview.frame.width/10, y:mainview.frame.width/15 + mainview.frame.width/2.5*4/3 + 30, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
        detail4.text = "購入に必要なcoin : "
        + "\(Int(self.pricenum))coin"
        detail4.textAlignment = NSTextAlignment.center
        mainview.addSubview(detail4)
    }
    
    func setupdetail5(){
        detail5.textColor = .red
        detail5.font = UIFont.systemFont(ofSize: screenWidth/35)
        detail5.frame = CGRect(x: mainview.frame.width/10, y:mainview.frame.width/15 + mainview.frame.width/2.5*4/3 + 50, width: mainview.frame.width*8/10, height: mainview.frame.height/12)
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
        var release = ""
        if(self.release == "general"){
            release = "movie"
        }else{
            release = "commovie"
        }
        if(Int(self.coinnum) >= Int(self.pricenum)){
                    let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("purchase").document(purchasedocumentid)
                    let db2 = Firestore.firestore().collection("users").document(uid).collection(release).document(purchasedocumentid)
                    let db3 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("coin").document("coin")
                    let db4 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("history").document()
                    let db5 = Firestore.firestore().collection("users").document(uid).collection("profithistory").document()
                    let db6 = Firestore.firestore().collection("users").document(uid).collection("profit").document("profit")
                    let db7 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("purchase").document("purchase")
            
                    Firestore.firestore().runTransaction({ [self] (transaction, errorPointer) -> Any? in
                        do {

                            let document: DocumentSnapshot = try transaction.getDocument(db)
                            let document2: DocumentSnapshot = try transaction.getDocument(db6)
                            let document3: DocumentSnapshot = try transaction.getDocument(db2)
                            if document.exists {
                                throw NSError(domain: "DocumentError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Document already exists"])
                            }
                            var profit = document2.data()?["profit"] as! Int
                            var bought = document3.data()?["bought"] as! Int
                            bought = bought + 1
                            var score = document3.data()?["bought"] as! Int
                            score = score + 5
                            profit = profit + Int(0.90*self.pricenum)
                            let newcoin = self.coinnum - self.pricenum
                            var Postdocument : [String : Any] = [:]
                            for elem in postdocument.data() {
                                let key = elem.key
                                let value = elem.value
                                if(key == "date"){
                                    Postdocument[key] = Timestamp(date: now0)
                                }else{
                                    Postdocument[key] = value
                                }
                            }
                            transaction.setData(Postdocument, forDocument: db)
                            transaction.updateData(["bought":bought,"score":score], forDocument: db2)
//                            transaction.setData(["date": Timestamp(date: now0),"coin": self.pricenum,"thumbnailurl":thumbnailurl,"uid": uid ,"posttext": posttext,"release":release,"purchasedocumentid":purchasedocumentid,"type":"work"], forDocument: db, merge: true)
                            transaction.updateData(["coin": newcoin], forDocument: db3)
                            transaction.setData(["date": Timestamp(date: now0), "coin": -self.pricenum, "content": "\(posttext)の動画を購入"], forDocument: db4, merge: true)
                            transaction.setData(["content": "\(commonprofileusername )が\(posttext)の動画を購入", "date": Timestamp(date: now0),"profit":0.90*self.pricenum], forDocument: db5, merge: true)
                            transaction.updateData(["profit":profit], forDocument: db6)
                            transaction.setData([purchasedocumentid:true], forDocument: db7, merge: true)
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
                            commonpopdown.intext.text = "購入が完了しました"
                            switch(from){
                            case "main":
                                if let parentVC = parentviewcontroller as? MainViewController {
                                    parentVC.purchaselist.append(purchasedocumentid)
                                    parentVC.imageviews.removeValue(forKey: purchasedocumentid)
                                    parentVC.maintableview.reloadRows(at: [index], with: .none)
                                }
                            case "public":
                                if let parentVC = parentviewcontroller as? profilepublicworks {
                                    parentVC.purchaselist.append(purchasedocumentid)
                                    parentVC.imageviews.removeValue(forKey: purchasedocumentid)
                                    parentVC.maintableview.reloadRows(at: [index], with: .none)
                                }
                            case "member":
                                if let parentVC = parentviewcontroller as? profilememberworks {
                                    parentVC.purchaselist.append(purchasedocumentid)
                                    parentVC.imageviews.removeValue(forKey: purchasedocumentid)
                                    parentVC.maintableview.reloadRows(at: [index], with: .none)
                                }
                            default:
                                break
                            }
                            self.presentingViewController?.dismiss(animated: true){
                                commonpopdown.popdown()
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


extension PurchaseWork: UIAdaptivePresentationControllerDelegate {
  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
//      n = 0
      self.getcoin()
//      self.getdate()
  }
}



