//
//  replyviewcontroller.swift
//  identity
//
//  Created by 森脇悠太 on 2022/08/17.

import CropViewController
import UIKit
import AVKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import PKHUD
import FirebaseStorage
import SwiftUI
import Dispatch
import Network
import SwipeMenuViewController
import Kronos

class replyviewcontroller: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate,UITabBarDelegate, UIGestureRecognizerDelegate{
    
    
    var postdate : Date!
    var profilebutton = UIButton()
    let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
    let profilename = UILabel()
    let member = UIButton()
    let maintableview = UITableView()
    var postpagecontrols : [Int : UIPageControl] = [:]
    var cellheight : [String : CGFloat] = [:]
    var profilebuttons : [String : UIButton] = [:]
    var images : [String : UIImage] = [:]
    var profilenames : [String : String] = [:]
    var posttexts  : [String : UILabel] = [:]
    var Username : [String : String] = [:]
    var scrollviews : [String : UIScrollView] = [:]
    var imageviews : [String : UIImageView] = [:]
    var cointexts  : [String : UIView] = [:]
    var Userimage : [String : UIImage] = [:]
    var coins : [String : Int] = [:]
    var purchaselist: [String] = []
    var rect = CGSize(width: 0, height: 0)
    var rect5 = CGSize(width: 0, height: 0)
    let subcolor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
    let personimageframe = CGRect(x: 0, y: 0, width: screenWidth/8 - 5, height: screenWidth/8 - 5)
    let personimagecenter = CGPoint(x:screenWidth/16, y:screenWidth/16)
    let profilebuttonfloat = CGFloat(screenWidth/16)
    let profilebuttonframe = CGRect(x: screenWidth/15, y: screenWidth/20, width: screenWidth/8, height: screenWidth/8)
    let profilebuttonbackgroundcolor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
    let profilebuttontintcolor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.7)
    let profilenametextColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
    let posttexttextColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
    let profilenameframe = CGRect(x: screenWidth/4, y: screenWidth/15, width: screenWidth/1.5, height: 20)
    let a3posttext = UITextView()
    var playerItem : AVPlayerItem!
    var videoPlayer = AVPlayer()
    var posttext = ""
    var asset : [String:AVURLAsset] = [:]
    //    var asset2 : [AVURLAsset] = []
    let capturingTime: CMTime = CMTimeMakeWithSeconds(Float64(0), preferredTimescale: 1)
    var maxWordCount: Int = 150 //最大文字数
    var wordCountLabel = UILabel()
    var fitssize : CGSize!
    let placeholder = "テキストを入力"
    let keyboardview = UIView()
    var isShown = false
    var keyboardPositionY : CGFloat!
    var tap1: UITapGestureRecognizer!
    var preuidimage = UIImage()
    let hideview = UIView()
    let hideviewtext = UILabel()
    var scrollBeginingPoint: CGFloat!
    var beginsectionviewpoint: CGFloat!
    var publicview : profilepublic! = nil
    var memberview : profilemember! = nil
    var stopsectionviewpoint : CGFloat!
    var gapHeight = screenHeight*0.75
    var fromkeyboardshow = false
    var documents = Array<QueryDocumentSnapshot>()
    var topdocument : QueryDocumentSnapshot!
    var headerview = UIView()
    let grobalsemaphore = DispatchSemaphore(value: 0)
    var n = 0
    var rootdocumentID = ""
    var rootuid = ""
    var roottype = ""
    var from = ""
    var selected = false
    var topheart : UIButton!
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        guard let topdocument = topdocument else{
            self.dismiss(animated: true, completion: nil)
            return
        }
        if let root = topdocument.get("root") {
            self.rootdocumentID = root as! String
            self.rootuid = topdocument.get("rootuid") as! String
            self.roottype = topdocument.get("roottype") as! String
        } else {
            self.rootdocumentID = topdocument.documentID
            self.rootuid = topdocument.get("uid") as! String
            findtype()
        }
        print(self.rootdocumentID,
              self.rootuid,
              self.roottype)

        // viewDidLoadなどで監視を設定
        tap1 = UITapGestureRecognizer(target: self, action: #selector(self.close(_:)))
        a3posttext.resignFirstResponder()
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow2(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide2(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        
        view.backgroundColor = mainColor
        setupmaintableview()
        postdatafromfirebase()
        fetchDataFromFirebase()
        setupposttext()
    }
    
    func postdatafromfirebase(){
        var blocklist : [String] = []
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("block").getDocuments(){ (post , error) in
            if error != nil {
                return
            }else{
                for document in post!.documents{
                    blocklist += [document.documentID]
                }
                guard let uid = self.topdocument.get("uid") as? String else{
                    self.dismiss(animated: true, completion: nil)
                    return
                }
                
                Firestore.firestore().collection("users").document(self.rootuid).collection(self.roottype).document(self.rootdocumentID).getDocument() { [self] (document, error) in
                    if let error = error {
                        // エラー処理
                        print("Error getting document: \(error)")
                        return
                    }
                    
                    if let document = document {
                        if let likes1 = document.get("likes") as? Int {
                            if let likes2 = self.topdocument.get("likes") as? Int, likes1 != likes2 {
                                self.selected = true
                            }
                        }
                        
                        n += 1
                        if n == 3 {
                            setupmaintableview()
                            maintableview.reloadData()
                        }
                    }
                }


                Firestore.firestore().collection("users").document(self.rootuid).collection(self.roottype).document(self.rootdocumentID).collection("reply").order(by :"date",descending: true).getDocuments(){ [self]  (documents , error) in
                    
                    if error != nil {
                        print(error)
                        return
                    }else{
                        if(documents == nil){
                            print("else")
                            self.documents.append(topdocument)
                            n += 1
                            if(n == 2){
                                setupmaintableview()
                                maintableview.reloadData()
                            }
                            return
                        }
                        print("come on")
                        var documentstemp = Array<QueryDocumentSnapshot>()
                        for document in documents!.documents{
                            let uid = document.get("uid") as! String
                            if(blocklist.contains(uid) == false){
                                documentstemp += [document]
                            }
                        }
//                        self.documents.append(topdocument)
                        self.documents = documentstemp
                        self.documents.insert(topdocument, at: 0)
                        n += 1
                        if(n == 3){
                            setupmaintableview()
                            maintableview.reloadData()
                        }
                    }
                }
            }
        }
    }
    
    func fetchDataFromFirebase() {
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("purchase").getDocuments() { [self] (purchaseSnapshot, error) in
            if let error = error {
                print("Error fetching blocklist: \(error.localizedDescription)")
                return
            }
            guard let purchaseSnapshot = purchaseSnapshot else { return }
            for document in purchaseSnapshot.documents {
                self.purchaselist.append(document.documentID)
            }
            n += 1
            if(n == 3){
                setupmaintableview()
                maintableview.reloadData()
            }
        }
    }
    
    func findtype(){
        let type = self.topdocument.get("type") as? String
        let release = self.topdocument.get("release") as? String
        var type0 = ""
        if(release == "general"){
            switch type{
            case "post":
                type0 = "posts"
            case "work":
                type0 = "works"
            case "video":
                type0 = "movie"
            case "chat":
                type0 = "chat"
            default :
                break
            }
        }else{
            switch type{
            case "post":
                type0 = "composts"
            case "work":
                type0 = "comworks"
            case "video":
                type0 = "commovie"
            case "chat":
                type0 = "comchat"
            default :
                break
            }
        }
        
        self.roottype = type0
    }
    
    func setupmaintableview(){
        maintableview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        maintableview.dataSource = self
        maintableview.delegate = self
        maintableview.tag = -1
        maintableview.backgroundColor = .clear
        maintableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        maintableview.contentInset = UIEdgeInsets(top: 0,left: 0, bottom: screenHeight,right: 0)
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(close(_:)))
        maintableview.addGestureRecognizer(tapGesture)
//        maintableview.tableHeaderView = headerview
        view.addSubview(maintableview)
        
        
    }

    
    func setupposttext(){
        a3posttext.resignFirstResponder()
        fitssize = self.a3posttext.sizeThatFits(CGSize(width: screenWidth*11/15, height: screenWidth*0.2))
        a3posttext.frame = CGRect(x:screenWidth/15, y:10, width: screenWidth*11.8/15, height: fitssize.height)
        a3posttext.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        a3posttext.delegate = self
        a3posttext.textColor = .white
        a3posttext.autocorrectionType = .yes
        a3posttext.keyboardType = .default
        a3posttext.returnKeyType = .default
        a3posttext.autocorrectionType = .no
        a3posttext.backgroundColor = UIColor(red: 20/255, green: 20/255, blue: 20/255, alpha: 1)
        a3posttext.delegate = self
        a3posttext.text = placeholder
        a3posttext.textColor = .darkGray
        a3posttext.layer.cornerRadius = 15
//        keyboardview.frame = CGRect(x:0, y:screenHeight*0.9, width: screenWidth, height: screenHeight)
        keyboardview.backgroundColor = .black
        keyboardview.addSubview(a3posttext)
        self.view.addSubview(keyboardview)
        self.view.bringSubviewToFront(keyboardview)
        if let navigationController = self.navigationController {
            if navigationController.viewControllers.first == self {
                keyboardview.frame = CGRect(x: 0, y: screenHeight*0.9, width: screenWidth, height: screenHeight)
            } else {
                keyboardview.frame = CGRect(x: 0, y: screenHeight*0.9 - screenWidth*0.21, width: screenWidth, height: screenHeight)
            }
        } else {
            keyboardview.frame = CGRect(x: 0, y: screenHeight*0.9, width: screenWidth, height: screenHeight)
        }

        let send = UIButton()
        send.frame = CGRect(x:screenWidth*13/15, y:0, width: screenWidth/15, height: screenWidth * 0.15)
        send.setImage(UIImage(systemName: "paperplane.fill"), for: .normal)
        send.addTarget(self, action:#selector(chat(_:)), for: .touchUpInside)
        keyboardview.addSubview(send)
    }
    
    
    
    
    
    func cantalart(){
        let alert = UIAlertController(title: "エラー", message: "投稿できませんでした", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
            //            self.dismiss(animated: true, completion: nil)
        }
        alert.addAction(ok)
        //ここまで追加
        present(alert, animated: true, completion: nil)
    }
    
    func cantalart2(){
        let alert = UIAlertController(title: "情報", message: "連投はできません。30秒以上開けてから再度投稿してください", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
            //            self.dismiss(animated: true, completion: nil)
        }
        alert.addAction(ok)
        //ここまで追加
        present(alert, animated: true, completion: nil)
    }
    
    
    @objc func backhome(_ sender : Any) {
        guard let navigationController = self.navigationController else {
            
            self.dismiss(animated: true, completion: nil)
            return
        }
        if (navigationController.popViewController(animated: true) == nil) {
            // popViewControllerが何も行われなかった場合
            dismiss(animated: true, completion: nil)
        }


    }
    
    
    @objc func close(_ sender : Any) {
        self.view.endEditing(true)
        
    }
    
    @objc func chat(_ sender : UIButton){
        sender.isEnabled = false
        a3posttext.isEditable = false
        var postdata : [String : Any] = [:]
        if a3posttext.text == placeholder{
            self.cantalart()
            sender.isEnabled = true
            a3posttext.isEditable = true
            return
        }
        guard let posttext = a3posttext.text else{
            self.cantalart()
            sender.isEnabled = true
            a3posttext.isEditable = true
            return
        }
        if(a3posttext.text! == ""){
            self.cantalart()
            sender.isEnabled = true
            a3posttext.isEditable = true
            return
        }
        a3posttext.text = ""
//        guard let uid = self.topdocument.get("uid") as? String else{
//            self.dismiss(animated: true, completion: nil)
//            sender.isEnabled = true
//            a3posttext.isEditable = true
//            return
//        }
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "com.sample")
        
        monitor.pathUpdateHandler = { [self] path in
            if path.status == .satisfied {
            } else {
                DispatchQueue.main.sync {
                    self.cantalart()
                    sender.isEnabled = true
                    a3posttext.isEditable = true
                    return
                }
            }
        }
        monitor.start(queue: queue)
        let db = Firestore.firestore().collection("users").document(rootuid).collection(self.roottype).document(self.rootdocumentID).collection("reply").document()
        let db2 = Firestore.firestore().collection("users").document(rootuid).collection(roottype).document(rootdocumentID)
        let db3 = Firestore.firestore().collection("users").document(rootuid).collection(roottype).document(rootdocumentID).collection("reply").document(topdocument.documentID)
        let db4 = Firestore.firestore().collection("home").document(rootdocumentID)
        
        if(topdocument.documentID == rootdocumentID){
                db4.getDocument(completion:{ document, error in
                    if let document = document {
                        if(document.exists){
                            var newcomment = document.data()?["comment"] as! Int
                            newcomment += 1
                            var newscore = document.data()?["score"] as! Int
                            newscore += 5
                            db4.updateData(["comment": newcomment,"score":newscore])
                            db2.updateData(["comment" : newcomment,"score":newscore])
                        }else{
                            db2.getDocument(completion:{ document, error in
                                if let document = document {
                                    if(document.exists){
                                        var newcomment = document.data()?["comment"] as! Int
                                        newcomment = newcomment + 1
                                        var newscore = document.data()?["score"] as! Int
                                        newscore += 5
                                        db2.updateData(["comment" : newcomment,"score":newscore])
                                    }
                                }
                            })
                        }
                    }
                })
        }
        if(self.wordCountLabel.text == "\(maxWordCount)"){
            self.cantalart()
            sender.isEnabled = true
            a3posttext.isEditable = true
            return
        }
        Clock.sync(completion:  { [self] now, offset in
            if let now = now{
                if let postdate = self.postdate{
                    print(now.timeIntervalSince(postdate))
                    if(now.timeIntervalSince(postdate) < 30){
                        self.cantalart2()
                        return
                    }
                }else{
                    self.postdate = now
                }
                let currentTimeStampInSecond = Int64(floor(now.timeIntervalSince1970 * 1000*(-1)))
                postdata["posttext"] = posttext
                postdata["date"] = Timestamp(date: now)
                postdata["uid"] = Auth.auth().currentUser!.uid
                postdata["likes"] = 0
                postdata["canapp"] = "canapp"
                postdata["comment"] = 0
                postdata["interested"] = []
                postdata["type"] = "post"
                postdata["score"] = 0
                postdata["impression"] = 0
                postdata["roottype"] = self.roottype
                postdata["rootuid"] = self.rootuid
                postdata["root"] = self.rootdocumentID
                postdata["parent"] = self.topdocument.documentID
                db.setData(postdata){ [self] error in
                    if error != nil {
                        self.cantalart()
                        sender.isEnabled = true
                        a3posttext.isEditable = true
                        return
                    }else{
                        commonpopdown.intext.text = "投稿が完了しました"
                        commonpopdown.popdown()
                        postdatafromfirebase()
                        sender.isEnabled = true
                        a3posttext.isEditable = true
                    }
                }
                
            }
            a3posttext.text = ""
            a3posttext.frame = CGRect(x:screenWidth/15, y:10, width: screenWidth*11.8/15, height: screenWidth * 0.1)
            a3posttext.resignFirstResponder()
        })
        
        
        
    }

    
    @objc func heartButtonTapped(_ sender: UIButton) {
        guard let cell = sender.superview?.superview?.superview as? UITableViewCell else {
            return
        }
        guard let indexPath = maintableview.indexPath(for: cell) else {
            return
        }
        guard let uid = self.documents[indexPath.row].get("uid") as? String else {
            return
        }
        guard let title = sender.currentTitle else{
            return
        }
        guard let titlenum = Int(title) else{
            return
        }
        var likes : Int!
        sender.isSelected.toggle()
        topheart.isSelected.toggle()
        if sender.isSelected {
            if let filledImage = UIImage(systemName: "heart.fill") {
                let pinkImage = filledImage.withTintColor(.systemPink, renderingMode: .alwaysOriginal)
                sender.setImage(pinkImage, for: .selected)
                topheart.setImage(pinkImage, for: .selected)
            }
            likes = titlenum + 1
            sender.setTitle(String(likes), for: .normal)
            topheart.setTitle(String(likes), for: .normal)
        } else {
            if let emptyImage = UIImage(systemName: "heart") {
                let grayImage = emptyImage.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
                sender.setImage(grayImage, for: .normal)
                topheart.setImage(grayImage, for: .normal)
            }
            likes = titlenum - 1
            sender.setTitle(String(likes), for: .normal)
            topheart.setTitle(String(likes), for: .normal)
        }

        let db = Firestore.firestore()
        let documentRef = db.collection("users").document(self.rootuid).collection(self.roottype).document(rootdocumentID).collection("reply").document(self.documents[indexPath.row].documentID)
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            do{
                let document: DocumentSnapshot = try transaction.getDocument(documentRef)
                guard var newlikes = document.get("likes") as? Int else{
                    return
                }
                if(sender.isSelected == true){
                    newlikes = newlikes + 1
                }else{
                    newlikes = newlikes - 1
                }
                transaction.updateData(["likes": newlikes], forDocument: documentRef)
                if let likedBy = document.data()?["likedBy"] as? [String: Bool], let isLiked = likedBy[Auth.auth().currentUser!.uid] {
                    if isLiked {
                        transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: false]], forDocument: documentRef, merge: true)
                    } else {
                        transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: true]], forDocument: documentRef, merge: true)
                    }
                } else {
                    transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: true]], forDocument: documentRef, merge: true)
                }
                return nil
            } catch let error {
                print("Error: \(error)")
                return nil
            }
        }){ (object, error) in
            if let error = error {
                print(error)
            } else {
            }
        }
    }
    
    
    @objc func heartButtonTapped2(_ sender: UIButton) {
        guard let cell = sender.superview?.superview?.superview as? UITableViewCell else {
            return
        }
        guard let indexPath = maintableview.indexPath(for: cell) else {
            return
        }
        guard let uid = self.documents[indexPath.row].get("uid") as? String else {
            return
        }
        guard let title = sender.currentTitle else{
            return
        }
        guard let titlenum = Int(title) else{
            return
        }
        var likes : Int!
        sender.isSelected.toggle()
        topheart.isSelected.toggle()
        if sender.isSelected {
            if let filledImage = UIImage(systemName: "heart.fill") {
                let pinkImage = filledImage.withTintColor(.systemPink, renderingMode: .alwaysOriginal)
                sender.setImage(pinkImage, for: .selected)
                topheart.setImage(pinkImage, for: .selected)
            }
            likes = titlenum + 1
            sender.setTitle(String(likes), for: .normal)
            topheart.setTitle(String(likes), for: .normal)
        } else {
            if let emptyImage = UIImage(systemName: "heart") {
                let grayImage = emptyImage.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
                sender.setImage(grayImage, for: .normal)
                topheart.setImage(grayImage, for: .normal)
            }
            likes = titlenum - 1
            sender.setTitle(String(likes), for: .normal)
            topheart.setTitle(String(likes), for: .normal)
        }
        
        let type = self.documents[indexPath.row].get("type") as? String
        var type0 = ""
        switch type{
        case "post":
            type0 = "posts"
        case "work":
            type0 = "works"
        case "video":
            type0 = "movie"
        case "chat":
            type0 = "chat"
        default :
            break
        }
        let db = Firestore.firestore()
        let documentRef = db.collection("home").document(rootdocumentID)
        let documentRef2 = db.collection("users").document(rootuid).collection(roottype).document(rootdocumentID)
//        let documentRef3 = db.collection("users").document(Auth.auth().currentUser!.uid).collection("likes").document(self.documents[indexPath.row].documentID)
        
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            do{
                let document: DocumentSnapshot = try transaction.getDocument(documentRef)
                guard var newlikes = document.get("likes") as? Int else{
                    return
                }
                if(sender.isSelected == true){
                    newlikes = newlikes + 1
                }else{
                    newlikes = newlikes - 1
                }
                transaction.updateData(["likes": newlikes], forDocument: documentRef)
                transaction.updateData(["likes": newlikes], forDocument: documentRef2)
                if let likedBy = document.data()?["likedBy"] as? [String: Bool], let isLiked = likedBy[Auth.auth().currentUser!.uid] {
                    if isLiked {
                        transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: false]], forDocument: documentRef, merge: true)
                        transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: false]], forDocument: documentRef2, merge: true)
                    } else {
                        transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: true]], forDocument: documentRef, merge: true)
                        transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: true]], forDocument: documentRef2, merge: true)
                    }
                } else {
                    transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: true]], forDocument: documentRef, merge: true)
                    transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: true]], forDocument: documentRef2, merge: true)
                }
                return nil
            } catch let error {
                print("Error: \(error)")
                return nil
            }
        }){ (object, error) in
            if let error = error {
                print(error)
            } else {
            }
        }
    }
    
    @objc func heartButtonTapped3(_ sender: UIButton) {
        guard let cell = sender.superview?.superview?.superview as? UITableViewCell else {
            return
        }
        guard let indexPath = maintableview.indexPath(for: cell) else {
            return
        }
        guard let uid = self.documents[indexPath.row].get("uid") as? String else {
            return
        }
        guard let title = sender.currentTitle else{
            return
        }
        guard let titlenum = Int(title) else{
            return
        }
        var likes : Int!
        sender.isSelected.toggle()
        topheart.isSelected.toggle()
        if sender.isSelected {
            if let filledImage = UIImage(systemName: "heart.fill") {
                let pinkImage = filledImage.withTintColor(.systemPink, renderingMode: .alwaysOriginal)
                sender.setImage(pinkImage, for: .selected)
                topheart.setImage(pinkImage, for: .selected)
            }
            likes = titlenum + 1
            sender.setTitle(String(likes), for: .normal)
            topheart.setTitle(String(likes), for: .normal)
        } else {
            if let emptyImage = UIImage(systemName: "heart") {
                let grayImage = emptyImage.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
                sender.setImage(grayImage, for: .normal)
                topheart.setImage(grayImage, for: .normal)
            }
            likes = titlenum - 1
            sender.setTitle(String(likes), for: .normal)
            topheart.setTitle(String(likes), for: .normal)
        }
        let db = Firestore.firestore()
        let documentRef = db.collection("users").document(rootuid).collection(roottype).document(rootdocumentID)
        
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            do{
                let document: DocumentSnapshot = try transaction.getDocument(documentRef)
                guard var newlikes = document.get("likes") as? Int else{
                    return
                }
                if(sender.isSelected == true){
                    newlikes = newlikes + 1
                }else{
                    newlikes = newlikes - 1
                }
                transaction.updateData(["likes": newlikes], forDocument: documentRef)
                if let likedBy = document.data()?["likedBy"] as? [String: Bool], let isLiked = likedBy[Auth.auth().currentUser!.uid] {
                    if isLiked {
                        transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: false]], forDocument: documentRef, merge: true)
                    } else {
                        transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: true]], forDocument: documentRef, merge: true)
                    }
                } else {
                    transaction.setData(["likedBy": [Auth.auth().currentUser!.uid: true]], forDocument: documentRef, merge: true)
                }
                return nil
            } catch let error {
                print("Error: \(error)")
                return nil
            }
        }){ (object, error) in
            if let error = error {
                print(error)
            } else {
            }
        }
    }
    
    @objc func govideo(_ sender: UITapGestureRecognizer){
        var assettmp : AVURLAsset!
        if(self.asset.keys.contains(self.documents[sender.view!.tag].documentID) == true){
            assettmp = self.asset[self.documents[sender.view!.tag].documentID]!
        }else{
            assettmp = AVURLAsset(url: URL(string: self.self.documents[sender.view!.tag].get("movieurl") as! String )!)
            self.asset[self.documents[sender.view!.tag].documentID] = assettmp
        }
        self.playerItem = AVPlayerItem(asset: assettmp)
        self.videoPlayer = AVPlayer(playerItem: playerItem)
        let playerView = AVPlayerViewController()
        playerView.player = self.videoPlayer
        self.present(playerView, animated: true)
    }
    
    @objc func gowork(_ sender: UITapGestureRecognizer){
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "WorksViewController") as! WorksViewController
        viewController.document = self.documents[sender.view!.tag]
        viewController.modalPresentationStyle = .overFullScreen
        present(viewController, animated: false, completion: nil)
    }
    
    
    @objc func purchasevideo(_ sender: UITapGestureRecognizer){
        // タップされたビューがUITableViewCellのサブビューであるか確認
        if let cell = sender.view?.superview?.superview as? UITableViewCell,
            let indexPath = self.maintableview.indexPath(for: cell) {
            let postText = (self.documents[indexPath.row].get("posttext") as? String) ?? ""
            let uid = (self.documents[indexPath.row].get("uid") as? String) ?? ""
            let coin = (self.documents[indexPath.row].get("coin") as? Int) ?? 0
            let thumbnailurl = self.documents[indexPath.row].get("thumbnail") as? String ?? ""
            
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let viewController = storyBoard.instantiateViewController(withIdentifier: "PurchaseVideo") as! PurchaseVideo
            viewController.from = "main"
            viewController.parentviewcontroller = self
            viewController.index = indexPath
            viewController.release = self.documents[indexPath.row].get("release") as? String ?? ""
            viewController.thumbnailurl = thumbnailurl
            viewController.uid = uid
            viewController.postdocument = self.documents[indexPath.row]
            viewController.modalPresentationStyle = .fullScreen
            viewController.purchasedocumentid = self.documents[indexPath.row].documentID
            if let imageView = sender.view as? UIImageView {
                let image = imageView.image
                viewController.thumbnailimage = image ?? UIImage()
            }
            viewController.pricenum = CGFloat(coin)
            viewController.posttext = postText
            present(viewController, animated: true, completion: nil)
        }
    }

    
    @objc func purchasework(_ sender: UITapGestureRecognizer){
        if let cell = sender.view?.superview?.superview as? UITableViewCell,
            let indexPath = self.maintableview.indexPath(for: cell) {
            let postText = (self.documents[indexPath.row].get("posttext") as? String) ?? ""
            let uid = (self.documents[indexPath.row].get("uid") as? String) ?? ""
            let coin = (self.documents[indexPath.row].get("coin") as? Int) ?? 0
            let thumbnailurl = self.documents[indexPath.row].get("thumbnail") as? String ?? ""
            
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let viewController = storyBoard.instantiateViewController(withIdentifier: "PurchaseWork") as! PurchaseWork
            viewController.from = "main"
            viewController.release = (self.documents[indexPath.row].get("release") as? String) ?? ""
            viewController.thumbnailurl = thumbnailurl
            viewController.uid = uid
            viewController.parentviewcontroller = self
            viewController.index = indexPath
            viewController.postdocument = self.documents[indexPath.row]
            viewController.modalPresentationStyle = .fullScreen
            viewController.purchasedocumentid = self.documents[indexPath.row].documentID
            if let imageView = sender.view as? UIImageView {
                let image = imageView.image
                viewController.thumbnailimage = image ?? UIImage()
            }
            viewController.pricenum = CGFloat(coin)
            viewController.posttext = postText
            present(viewController, animated: true, completion: nil)
        }
    }
    
    @objc func goprofile(_ sender: UIButton) {
        guard let cell = sender.superview?.superview as? UITableViewCell else {
            return
        }
        guard let indexPath = maintableview.indexPath(for: cell) else {
            return
        }
        if let uid = documents[indexPath.row].get("uid") as? String {
            preUID = uid
            let db = Firestore.firestore()
            let docRef = db.collection("users").document(preUID)
            
            docRef.getDocument { (document, error) in
                if let document = document, document.exists {
                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
                    let viewController = storyBoard.instantiateViewController(withIdentifier: "profileViewController") as! profileViewController
                    viewController.uid = uid
                    let navigationController = UINavigationController(rootViewController: viewController)
                    navigationController.modalPresentationStyle = .fullScreen
                    self.present(navigationController, animated: true, completion: nil)
                }
            }
        }
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tap1 = UITapGestureRecognizer(target: self, action: #selector(self.close(_:)))
        
        tap1.delegate = self
        tap1.numberOfTapsRequired = 1
        
    }
    
    
    //    @objc func foreground(notification: Notification) {
    //    }
    //    @objc func background(notification: Notification) {
    //        if(isShown == true){
    //            isShown = false
    //            self.view.transform = CGAffineTransform.identity
    //            self.keyboardview.transform = CGAffineTransform.identity
    //            self.view.endEditing(true)
    //
    //        }
    //    }
    
    @objc func keyboardWillShow2(_ notification: NSNotification) {
        
        print("a")
        if let userInfo = notification.userInfo,
           let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
            // キーボードの高さを取得
            let keyboardHeight = keyboardFrame.size.height
            
            if(isShown == false){
                isShown = true
                fromkeyboardshow = true
                self.fitssize = self.a3posttext.sizeThatFits(CGSize(width: screenWidth*11/15, height: screenWidth*0.09))
                self.a3posttext.frame = CGRect(x:screenWidth/15, y:10, width: screenWidth*11/15, height: self.fitssize.height)
                if let navigationController = self.navigationController {
                    if navigationController.viewControllers.first == self {
                        self.gapHeight = screenHeight*0.9 - keyboardHeight
                    } else {
                        self.gapHeight = screenHeight*0.9 - keyboardHeight - screenWidth*0.21
                    }
                } else {
                    self.gapHeight = screenHeight*0.9 - keyboardHeight
                }
                self.maintableview.contentOffset.y += self.gapHeight
                self.keyboardview.frame.origin.y = self.gapHeight - self.a3posttext.frame.height + screenHeight*0.05
            }
        }
        
    }
    
    @objc func keyboardWillHide2(_ notification: NSNotification) {
        print("b")
        if(isShown == true){
            isShown = false
            if let navigationController = self.navigationController {
                if navigationController.viewControllers.first == self {
                    self.keyboardview.frame.origin.y = screenHeight*0.9
                } else {
                    self.keyboardview.frame.origin.y = screenHeight*0.9 - screenWidth*0.21
                }
            } else {
                self.keyboardview.frame.origin.y = screenHeight*0.9
            }
            
            self.a3posttext.frame = CGRect(x:screenWidth/15, y:10, width: screenWidth*11.8/15, height: screenWidth*0.09)
        }
    }
    
    @objc func report(_ sender : UIButton){
        let alert = UIAlertController(title: "報告", message: "", preferredStyle: .actionSheet)//←ここを変更
        let report = UIAlertAction(title: "この投稿を報告する", style: .destructive) { [self] (action) in
            
            Firestore.firestore().collection("report").document().setData(
                [   "reporteduid" :documents[sender.tag].get("uid") as! String,
                    "wayuid":documents[sender.tag].get("uid") as! String,
                    "waycollection" : "chat",
                    "documentid" : documents[sender.tag].documentID
                ]
            ){_ in
                let alert: UIAlertController = UIAlertController(title: "情報", message: "報告が完了しました", preferredStyle:  UIAlertController.Style.alert)
                
                let defaultAction: UIAlertAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler:{
                    (action: UIAlertAction!) -> Void in
                    print("OK")
                })
                
                
                alert.addAction(defaultAction)
                present(alert, animated: true, completion: nil)
                
            }
            
            
            
            
        }
        
        let block = UIAlertAction(title: "このユーザーをブロックする", style: .destructive) { [self] (action) in
            let alertController = UIAlertController(title: "警告", message: "ブロックをするとこのユーザーの投稿が見えなくなります", preferredStyle: .alert)
            
            let okAction = UIAlertAction(title: "ブロック", style: .destructive) { (action) in
                Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("block").document(documents[sender.tag].get("uid") as! String).setData(
                    ["uid" : documents[sender.tag].get("uid"),
                     "profileimagepath" : documents[sender.tag].get("image"),
                     "name" : documents[sender.tag].get("name")]
                ){_ in
                    let alert: UIAlertController = UIAlertController(title: "情報", message: "ブロックが完了しました", preferredStyle:  UIAlertController.Style.alert)
                    let defaultAction: UIAlertAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler:{
                        (action: UIAlertAction!) -> Void in
                    })
                    alert.addAction(defaultAction)
                    present(alert, animated: true, completion: nil)
                    
                }
            }
            let cancelAction = UIAlertAction(title: "キャンセル", style: .cancel) { (action) in
            }
            alertController.addAction(okAction)
            alertController.addAction(cancelAction)
            present(alertController, animated: true, completion: nil)
            
        }
        let cancel = UIAlertAction(title: "キャンセル", style: .cancel) { (acrion) in
        }
        alert.addAction(cancel)
        alert.addAction(report)
        alert.addAction(block)
        present(alert, animated: true, completion: nil)
    }
    
    
    @objc func deletepost(_ sender : UIButton){
        let alert = UIAlertController(title: "報告", message: "", preferredStyle: .actionSheet)//←ここを変更
        let delete = UIAlertAction(title: "この投稿を削除する", style: .destructive) { [self] (action) in
            let alert: UIAlertController = UIAlertController(title: "アラート表示", message: "この投稿を削除してもよろしいですか？", preferredStyle:  UIAlertController.Style.alert)
            
            let defaultAction: UIAlertAction = UIAlertAction(title: "削除", style: UIAlertAction.Style.destructive, handler:{
                (action: UIAlertAction!) -> Void in
                guard let uid = self.documents[sender.tag].data()["uid"] as? String else{
                    return
                }
//                let db4 = Firestore.firestore().collection("users").document(rootuid).collection(roottype).document(self.documents[sender.tag].documentID).collection("reply")
////                if let comment = self.documents[sender.tag].data()["comment"] as? Int,comment > 0{
//                    let batch = Firestore.firestore().batch()
//                    db4.getDocuments { (querySnapshot, error) in
//                        if let error = error {
//                            print("Error getting documents: \(error)")
//                        } else {
//                            for document in querySnapshot!.documents {
//                                batch.deleteDocument(document.reference)
//                            }
//                            batch.commit { (error) in
//                                if let error = error {
//                                    print("Error committing batch: \(error)")
//                                } else {
//                                    print("Batch delete successful")
//                                }
//                            }
//                        }
//                    }
//                }
                Firestore.firestore().collection("users").document(rootuid).collection(roottype).document(rootdocumentID).collection("reply").document(self.documents[sender.tag].documentID).delete(){_ in
                        let alert: UIAlertController = UIAlertController(title: "情報", message: "削除が完了しました", preferredStyle:  UIAlertController.Style.alert)
                        
                        let defaultAction: UIAlertAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler:{
                            (action: UIAlertAction!) -> Void in
                            self.documents.remove(at: sender.tag)
                            maintableview.reloadData()
                        })
                        
                        
                        alert.addAction(defaultAction)
                        present(alert, animated: true, completion: nil)
                        
                    }
                
            })
            // キャンセルボタン
            let cancelAction: UIAlertAction = UIAlertAction(title: "キャンセル", style: UIAlertAction.Style.cancel, handler:{
                (action: UIAlertAction!) -> Void in
                print("Cancel")
            })
            
            alert.addAction(cancelAction)
            alert.addAction(defaultAction)
            
            present(alert, animated: true, completion: nil)
            
            
        }
        
        let cancel = UIAlertAction(title: "キャンセル", style: .cancel) { (acrion) in
        }
        alert.addAction(cancel)
        alert.addAction(delete)
        present(alert, animated: true, completion: nil)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    func deleteAllFilesFromStorage(urls: [String], currentIndex: Int = 0, completion: @escaping () -> Void) {
        guard currentIndex < urls.count else {
            // すべてのファイルが削除された場合にcompletionを実行
            completion()
            return
        }
        
        let currentURL = urls[currentIndex]
        if(isValidURL(urlString: currentURL) == false){
            deleteAllFilesFromStorage(urls: urls, currentIndex: currentIndex + 1, completion: completion)
            return
        }
        // Firebase Storageへの参照を取得
        let storage = Storage.storage()
        
        // 削除対象のファイルの参照を取得
        let storageRef = storage.reference(forURL: currentURL)
        // ファイルを削除
        storageRef.delete { [self] error in
            if let error = error {
                print("Error deleting file \(currentURL): \(error.localizedDescription)")
            } else {
                print("File deleted successfully: \(currentURL)")
            }
            
            // 次のファイルに進む
            deleteAllFilesFromStorage(urls: urls, currentIndex: currentIndex + 1, completion: completion)
        }
        
        
        func isValidURL(urlString: String) -> Bool {
            if let url = URL(string: urlString) {
                return UIApplication.shared.canOpenURL(url)
            }
            return false
        }
        
    }
    
}
extension replyviewcontroller: UITableViewDataSource {
    
    func setuppostscroll(postscrollview:UIScrollView,indexPath: IndexPath,cell:UITableViewCell){
        
        let posttext = UILabel()
        posttext.text = self.documents[indexPath.row].get("posttext") as? String
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        
        postscrollview.frame = CGRect(x:0, y: screenWidth * 0.2 + 20 + rect2.height, width: screenWidth, height: screenWidth*4/3)
        
        
        postscrollview.backgroundColor = mainColor
        postscrollview.contentSize = CGSize(width:screenWidth * CGFloat(countImageUrls(documentdata: self.documents[indexPath.row].data())), height:screenWidth*4/3)
        postscrollview.delegate = self
        postscrollview.isPagingEnabled = true
        postscrollview.showsHorizontalScrollIndicator = false
        scrollviews[self.documents[indexPath.row].documentID] = postscrollview
        cell.contentView.addSubview(postscrollview)
        
        
    }
    
    func setuppagecontroll(postpagecontrol:UIPageControl,indexPath: IndexPath,cell:UITableViewCell){
        let posttext = UILabel()
        posttext.text = self.documents[indexPath.row].get("posttext") as? String
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        
        postpagecontrol.frame = CGRect(x:0, y: screenWidth*0.2 + screenWidth*4/3 + 20 + rect2.height, width: screenWidth, height: screenWidth/15)
        postpagecontrol.hidesForSinglePage = true
        
        postpagecontrol.isUserInteractionEnabled = false
        postpagecontrol.numberOfPages = countImageUrls(documentdata: self.documents[indexPath.row].data())
        cell.contentView.addSubview(postpagecontrol)
    }
    
    func setcommentlike(indexPath:IndexPath,cell:UITableViewCell,hasscroll:Bool){
        let posttext = UILabel()
        posttext.text = self.documents[indexPath.row].get("posttext") as? String
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        let container = UIView()
        if(hasscroll == true){
            container.frame = CGRect(x:0, y: screenWidth*0.2 + screenWidth*4/3 + 50 + rect2.height, width: screenWidth, height: screenWidth/15)
        }else{
            container.frame = CGRect(x: 0, y:screenWidth*0.1 + 30 + rect2.height, width: screenWidth, height: screenWidth/10)
        }
        let commentbutton = UIButton(type: .system)
        commentbutton.setTitle(String(self.documents[indexPath.row].get("message") as? Int ?? 0) , for: .normal)
        let inset: CGFloat = 2
        if let image = UIImage(systemName: "message"){
            let whiteImage = image.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
            commentbutton.setImage(whiteImage, for: .normal)
            commentbutton.imageView?.contentMode = .scaleAspectFit
            let inset: CGFloat = 2
            commentbutton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
            commentbutton.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
            commentbutton.frame = CGRect(x: screenWidth/15 - 30, y:0, width: screenWidth/4, height: screenWidth/10)
        }
        commentbutton.setTitleColor(.darkGray, for: .normal)
        container.addSubview(commentbutton)
        let heartbutton = UIButton(type: .custom)
        heartbutton.setTitle(String(self.documents[indexPath.row].get("likes") as? Int ?? 0), for: .normal)
        if let likedByDict = self.documents[indexPath.row].get("likedBy") as? [String: Bool],
           let likedByUID = likedByDict[Auth.auth().currentUser!.uid] ,likedByUID == true{
            if let image = UIImage(systemName: "heart.fill") {
                let whiteImage = image.withTintColor(.systemPink, renderingMode: .alwaysOriginal)
                heartbutton.setImage(whiteImage, for: .normal)
                heartbutton.imageView?.contentMode = .scaleAspectFit
                heartbutton.isSelected = true
                let inset: CGFloat = 2
                heartbutton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
                heartbutton.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
                heartbutton.frame = CGRect(x: screenWidth/15 + screenWidth/6 - 30, y:0, width: screenWidth/4, height: screenWidth/10)
            }
        } else {
            if let image = UIImage(systemName: "heart") {
                let whiteImage = image.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
                heartbutton.setImage(whiteImage, for: .normal)
                heartbutton.imageView?.contentMode = .scaleAspectFit
                let inset: CGFloat = 2
                heartbutton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
                heartbutton.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
                heartbutton.frame = CGRect(x: screenWidth/15 + screenWidth/6 - 30, y:0, width: screenWidth/4, height: screenWidth/10)
            }
        }
        if(selected && self.documents[indexPath.row].documentID == topdocument.documentID){
            if let titlenum = self.documents[indexPath.row].get("likes") as? Int {
                var likes : Int!
                heartbutton.isSelected.toggle()
                if heartbutton.isSelected {
                    if let filledImage = UIImage(systemName: "heart.fill") {
                        let pinkImage = filledImage.withTintColor(.systemPink, renderingMode: .alwaysOriginal)
                        heartbutton.setImage(pinkImage, for: .selected)
                    }
                    likes = titlenum + 1
                    heartbutton.setTitle(String(likes), for: .normal)
                } else {
                    if let emptyImage = UIImage(systemName: "heart") {
                        let grayImage = emptyImage.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
                        heartbutton.setImage(grayImage, for: .normal)
                    }
                    likes = titlenum - 1
                    heartbutton.setTitle(String(likes), for: .normal)
                }
            }
        }
        heartbutton.setTitleColor(.darkGray, for: .normal)
        if(self.documents[indexPath.row].documentID == rootdocumentID){
            if(self.from == "main"){
                heartbutton.addTarget(self, action: #selector(heartButtonTapped2(_:)), for: .touchUpInside)
            }else{
                heartbutton.addTarget(self, action: #selector(heartButtonTapped3(_:)), for: .touchUpInside)
            }
        }else{
            heartbutton.addTarget(self, action: #selector(heartButtonTapped(_:)), for: .touchUpInside)
        }
        
        container.addSubview(heartbutton)
        cell.contentView.addSubview(container)
        self.cointexts[self.documents[indexPath.row].documentID] = container
    }
    
    func countImageUrls(documentdata: [String: Any]) -> Int {
        var imageUrlCount = 0
        for key in documentdata.keys {
            if key.hasPrefix("imageurl") {
                imageUrlCount += 1
            }
        }
        return imageUrlCount
    }

    
    func setimage(indexPath:IndexPath,postscrollview:UIScrollView){
        
        DispatchQueue.global().async{ [self] in
            for index in 0 ..< (countImageUrls(documentdata: self.documents[indexPath.row].data())){
                var data = Data()
                do{
                    data = try Data(contentsOf: URL(string: self.documents[indexPath.row].get("imageurl" + String(index)) as! String )!)
                    DispatchQueue.main.async{ [self] in
                        let image = UIImage(data: data)!
                        //                        DispatchQueue.main.sync {
                        let imageView = UIImageView(frame: CGRect(x:screenWidth * CGFloat(index), y: 0, width: screenWidth, height: screenWidth*4/3))
                        imageView.image = image
                        imageView.contentMode = .scaleAspectFit
                        postscrollview.addSubview(imageView)
                    }
                }catch{
                }

            }
        }
    }
    
    func setupmovie(indexPath:IndexPath,postscrollview:UIScrollView){
        
        DispatchQueue.global().async{ [self] in
            var frameForTimes = [NSValue]()
            let assettmp = AVURLAsset(url: URL(string: self.documents[indexPath.row].get("movieurl") as! String )!)
            //            print("tmp",assettmp)
            let imageGenerator = AVAssetImageGenerator(asset: assettmp)
            imageGenerator.requestedTimeToleranceAfter = CMTime.zero
            imageGenerator.requestedTimeToleranceBefore = CMTime.zero
            frameForTimes.append(NSValue(time: self.capturingTime))
            
            imageGenerator.appliesPreferredTrackTransform = true
            grobalsemaphore.signal()
            imageGenerator.generateCGImagesAsynchronously(forTimes: frameForTimes, completionHandler: { [self] requestedTime, image, actualTime, result, error in
                DispatchQueue.main.async {
                    let imageView = UIImageView(frame: CGRect(x:0, y: 0, width: screenWidth, height: screenWidth*4/3))
                    imageView.image = UIImage(cgImage: image!)
                    self.asset[self.documents[indexPath.row].documentID] = assettmp
                    
                    imageView.contentMode = .scaleAspectFit
                    let playview = UIImageView()
                    playview.image = UIImage(systemName: "play.circle.fill")
                    playview.frame = CGRect(x: imageView.frame.size.width/2 - screenWidth/20, y: imageView.frame.size.height/2 - screenWidth/20, width: screenWidth/10, height: screenWidth/10)
                    imageView.addSubview(playview)
                    playview.tintColor = UIColor(.white)
                    postscrollview.addSubview(imageView)
                    
                    let tap = UITapGestureRecognizer(target: self, action: #selector(self.govideo(_:)))
                    tap.delegate = self
                    tap.numberOfTapsRequired = 1
                    postscrollview.addGestureRecognizer(tap)
                }
                grobalsemaphore.wait()
            })
            
            
        }
        
    }
    
    func cellheight(indexPath:IndexPath) -> CGFloat{
        let posttext = UILabel()
        posttext.text = self.documents[indexPath.row].get("posttext") as? String
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        
        switch self.documents[indexPath.row].get("type") as! String{
        case "post":
            if(self.cellheight.keys.contains(self.documents[indexPath.row].documentID) == false){
                if(self.documents[indexPath.row].data().keys.contains("imageurl0") == true||self.documents[indexPath.row].data().keys.contains("movieurl") == true){
                    
                    cellheight[self.documents[indexPath.row].documentID] = screenWidth*1.64 + 60 + rect2.height
                    
                    return screenWidth*1.64 + 60 + rect2.height
                }else{
                    
                    cellheight[self.documents[indexPath.row].documentID] = screenWidth*0.24 + rect2.height + 20
                    
                    
                    return screenWidth*0.24 + rect2.height + 20
                }
            }else{
                return cellheight[self.documents[indexPath.row].documentID] ?? 0
            }
        case "video":
            if(self.cellheight.keys.contains(self.documents[indexPath.row].documentID) == false){
                cellheight[self.documents[indexPath.row].documentID] = screenWidth*13/15*9/16 + rect2.height + screenWidth*0.35 + 20
                return screenWidth*13/15*9/16 + rect2.height  + screenWidth*0.35 + 20
            }else{
                return cellheight[self.documents[indexPath.row].documentID] ?? 0
            }
        case "work":
            if(cellheight.keys.contains(self.documents[indexPath.row].documentID) == false){
                cellheight[self.documents[indexPath.row].documentID] = screenWidth*13/15*4/3 + rect2.height + screenWidth*0.35 + 20
                return screenWidth*13/15*4/3 + rect2.height  + screenWidth*0.35 + 20
            }else{
                return cellheight[self.documents[indexPath.row].documentID] ?? 0
            }
        case "chat":
            if(self.cellheight.keys.contains(self.documents[indexPath.row].documentID) == false){
                
            cellheight[self.documents[indexPath.row].documentID] = screenWidth*0.24 + rect2.height + 20
            
            return screenWidth*0.24 + rect2.height + 20
                
            }else{
                return cellheight[self.documents[indexPath.row].documentID] ?? 0
            }
        default: break
        }
        
        return screenWidth*1.64 + 30 + rect2.height
    }
    
    func setuptextelse(cell:UITableViewCell,indexPath:IndexPath){
        let profilename2 = UILabel()
        let profilebutton2 = UIButton()
        let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
        personimage.frame = self.personimageframe
        personimage.center = self.personimagecenter
        profilebutton2.layer.cornerRadius = self.profilebuttonfloat
        profilebutton2.clipsToBounds = true
        profilebutton2.addSubview(personimage)
        
        
        profilebutton2.frame = self.profilebuttonframe
        profilebutton2.backgroundColor = profilebuttonbackgroundcolor
        profilebutton2.tintColor = profilebuttonbackgroundcolor
        profilebutton2.layer.borderColor = profilebuttontintcolor.cgColor
        profilebutton2.addTarget(self,action: #selector(goprofile),
                                 for: UIControl.Event.touchUpInside)
        cell.contentView.addSubview(profilebutton2)
        
        profilename2.frame = self.profilenameframe
        profilename2.textColor = self.profilenametextColor
        profilename2.font = UIFont.boldSystemFont(ofSize: 17)
        cell.contentView.addSubview(profilename2)
        
        let reportbutton = UIButton()
        reportbutton.frame = CGRect(x: screenWidth*14/15 - 20, y: screenWidth/20  - 10, width: 30, height: 30)
        let reportimage = UIImageView(image: UIImage(systemName: "ellipsis"))
        reportimage.frame = CGRect(x: 0, y: 0, width: 25, height: 7)
        reportimage.center = CGPoint(x: 15, y: 15)
        reportimage.tintColor = .gray
        reportbutton.addSubview(reportimage)
        reportbutton.tag = indexPath.row
        //        reportbutton.backgroundColor = .red
        
        cell.contentView.addSubview(reportbutton)
        
        let uid = self.documents[indexPath.row].get("uid") as! String
        if(uid == Auth.auth().currentUser!.uid){
            reportbutton.addTarget(self,action: #selector(deletepost),
                                   for: UIControl.Event.touchUpInside)
        }else{
            reportbutton.addTarget(self,action: #selector(report),
                                   for: UIControl.Event.touchUpInside)
        }
        
        if(self.Userimage.keys.contains(uid)){
            profilebutton2.setImage(self.Userimage[uid], for: .normal)
            personimage.removeFromSuperview()
        }else{
            let imagepath = "images/Optional(\"\(uid)\")/profile.png"
            var image = UIImage()
            let storage = Storage.storage()
            let reference = storage.reference(withPath: imagepath)
            
            reference.getData(maxSize: 1 * 1024 * 1024) {  data, error in
                if error != nil {
                    
                } else {
                    if(data != nil){
                        image = UIImage(data: data!)!
                        profilebutton2.setImage(image, for: .normal)
                        personimage.removeFromSuperview()
                        
                        self.Userimage = [uid : image]
                    }
                    
                }
            }
            
        }
        
        if(self.Username.keys.contains(uid)){
            profilename2.text = self.Username[uid]
        }else{
            DispatchQueue.global().async{ [self] in
                
                Firestore.firestore().collection("users").document(documents[indexPath.row].get("uid") as! String).getDocument(){ (data2 , error) in
                    
                    
                    if error != nil {
                        
                        return
                    }else{
                        profilename2.text = (data2?.get("name") as! String)
                        
                        self.Username = [uid : data2?.get("name") as! String]
                        
                    }
                }
            }
        }
        
        if(posttexts.keys.contains(self.documents[indexPath.row].documentID) == false){
            let posttext = UILabel()
            posttext.text = self.documents[indexPath.row].get("posttext") as? String
            posttext.numberOfLines = 0
            let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
            posttext.frame = CGRect(x: screenWidth/4, y: screenWidth/20 + imagesize2/2 - 10 + screenWidth/15, width: rect2.width, height: rect2.height)
            posttext.numberOfLines = 0
            posttext.textColor = posttexttextColor
            cell.contentView.addSubview(posttext)
            
            self.posttexts[self.documents[indexPath.row].documentID] = posttext
            
        }else{
            if let posttext = posttexts[self.documents[indexPath.row].documentID]{
                cell.contentView.addSubview(posttext)
            }
            
            
        }
        
    }
    
    
    func setupvideo(cell:UITableViewCell,indexPath:IndexPath){
        
        let reportbutton = UIButton()
        reportbutton.frame = CGRect(x: screenWidth*14/15 - 20, y: screenWidth/20  - 10, width: 30, height: 30)
        let reportimage = UIImageView(image: UIImage(systemName: "ellipsis"))
        reportimage.frame = CGRect(x: 0, y: 0, width: 25, height: 7)
        reportimage.center = CGPoint(x: 15, y: 15)
        reportimage.tintColor = .gray
        reportbutton.addSubview(reportimage)
        reportbutton.tag = indexPath.row
        //        reportbutton.backgroundColor = .red
        
        reportbutton.addTarget(self,action: #selector(report),
                               for: UIControl.Event.touchUpInside)
        
        cell.contentView.addSubview(reportbutton)
        
        if(imageviews.keys.contains(self.documents[indexPath.row].documentID) == true){
            if let imageview = self.imageviews[self.documents[indexPath.row].documentID],let cointext = self.cointexts[self.documents[indexPath.row].documentID]{
                cell.contentView.addSubview(imageview)
                cell.contentView.addSubview(cointext)
                return
            }
        }
        
        
        
        let posttext = UILabel()
        posttext.text = (self.documents[indexPath.row].get("posttext") as? String)!
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        
        let imageView = UIImageView(frame: CGRect(x:screenWidth/15, y:screenWidth*0.1 + 20 + rect2.height + screenWidth/15 + 20, width: screenWidth*13/15, height: screenWidth*13/15*9/16))
        
        let container = UIView()
        container.frame = CGRect(x: 0, y:screenWidth*0.1 + 20 + rect2.height + screenWidth/15 + 30 + screenWidth*13/15*9/16, width: screenWidth, height: screenWidth/10)
        let button = UIButton(type: .system)
        if(String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) == "0"){
            button.setTitle("FREE", for: .normal)
        }else{
            button.setTitle(String((self.documents[indexPath.row].get("coin") as? Int) ?? 0), for: .normal)
            self.coins[self.documents[indexPath.row].documentID] = self.documents[indexPath.row].get("coin") as? Int
            if let image = UIImage(systemName: "c.circle") {
                let whiteImage = image.withTintColor(.white, renderingMode: .alwaysOriginal)
                button.setImage(whiteImage, for: .normal)
                button.imageView?.contentMode = .scaleAspectFit
                let inset: CGFloat = 2
                button.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
                button.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
            }
        }
        var ispurchased = false
        button.setTitleColor(.white, for: .normal)
        //        button.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
        button.contentHorizontalAlignment = .right
        if(self.purchaselist.contains(self.documents[indexPath.row].documentID) || (self.documents[indexPath.row].get("uid") as! String == Auth.auth().currentUser?.uid && String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) != "0")){
            button.frame = CGRect(x: screenWidth/15, y:0, width: screenWidth*12/15 - 10, height: screenWidth/10)
            let checkImageView = UIImageView()
            let image = UIImage(named:"check")
            checkImageView.image = image
            checkImageView.frame = CGRect(x: screenWidth*13/15, y:screenWidth/45, width: screenWidth/15 - screenWidth/45, height: screenWidth/15 - screenWidth/45)
            container.addSubview(checkImageView)
            ispurchased = true
        }else{
            button.frame = CGRect(x: screenWidth/15, y:0, width: screenWidth*13/15 - 10, height: screenWidth/10)
        }
        container.addSubview(button)
        cell.contentView.addSubview(container)
        self.cointexts[self.documents[indexPath.row].documentID] = container
        
        
        imageView.contentMode = .scaleAspectFit
        imageView.tag = indexPath.row
        imageView.layer.cornerRadius = screenWidth*0.05
        imageView.clipsToBounds = true
        var tap = UITapGestureRecognizer(target: self, action: #selector(self.purchasevideo(_:)))
        if(String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) == "0" || ispurchased == true){
            tap = UITapGestureRecognizer(target: self, action: #selector(self.govideo(_:)))
        }
        tap.delegate = self
        tap.numberOfTapsRequired = 1
        imageView.addGestureRecognizer(tap)
        imageView.isUserInteractionEnabled = true
        cell.contentView.addSubview(imageView)
        DispatchQueue.global().async{ [self] in
            var data = Data()
            do{
                data = try Data(contentsOf: URL(string: self.documents[indexPath.row].get("thumbnail") as! String)!)
                DispatchQueue.main.async{
                    let image = UIImage(data: data)!
                    //                        DispatchQueue.main.sync {
                    
                    imageView.image = image
                    self.imageviews[self.documents[indexPath.row].documentID] = imageView
                }
            }catch{
            }

        }
        let durationlabel = UILabel()
        do{
            DispatchQueue.global().async{ [self] in
                if(self.asset.keys.contains(self.documents[indexPath.row].documentID) == false){
                    self.asset[self.documents[indexPath.row].documentID] = AVURLAsset(url: URL(string: self.documents[indexPath.row].get("movieurl") as! String )!)
                }
                if let video = self.asset[self.documents[indexPath.row].documentID]{
                    let durationTime = TimeInterval(round(Float(video.duration.value) / Float(video.duration.timescale)))
                    let hou = Int(durationTime / 3600)
                    let min = Int(durationTime / 60)
                    let sec = Int(round(durationTime.truncatingRemainder(dividingBy: 60)))
                    var duration = ""
                    if(hou >= 10){
                        duration = String(format: "%02d:%02d:%02d", hou, min, sec)
                    }else if(hou >= 1){
                        duration = String(format: "%01d:%02d:%02d", hou, min, sec)
                    }else if(min >= 10){
                        duration = String(format: "%02d:%02d", min, sec)
                    }else if(min >= 1){
                        duration = String(format: "%01d:%02d", min, sec)
                    }else{
                        duration = String(format: "%01d:%02d", min, sec)
                    }
                    DispatchQueue.main.async{
                        imageView.addSubview(durationlabel)
                        durationlabel.text = duration
                        durationlabel.textAlignment = NSTextAlignment.center
                        durationlabel.layer.cornerRadius = screenWidth*0.01
                        durationlabel.clipsToBounds = true
                        durationlabel.textColor = .white
                        durationlabel.backgroundColor = UIColor(white: 0, alpha: 0.7)
                        let rect = (durationlabel.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: screenWidth*0.05)))
                        durationlabel.frame = CGRect(x: imageView.frame.width*29/30 - rect.width - screenWidth*0.01, y: imageView.frame.height*14/15 - screenWidth*0.06, width: rect.width + screenWidth*0.01, height: screenWidth*0.06)
                        
                    }
                }
            }
        }catch{
            
        }
        
        let commentbutton = UIButton(type: .system)
        commentbutton.setTitle(String(self.documents[indexPath.row].get("message") as? Int ?? 0) , for: .normal)
        let inset: CGFloat = 2
        if let image = UIImage(systemName: "message") {
            let whiteImage = image.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
            commentbutton.setImage(whiteImage, for: .normal)
            commentbutton.imageView?.contentMode = .scaleAspectFit
            let inset: CGFloat = 2
            commentbutton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
            commentbutton.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
            commentbutton.frame = CGRect(x: screenWidth/15 - 30, y:0, width: screenWidth/4, height: screenWidth/10)
        }
        commentbutton.setTitleColor(.darkGray, for: .normal)
        container.addSubview(commentbutton)
        let heartbutton = UIButton(type: .custom)
        heartbutton.setTitle(String(self.documents[indexPath.row].get("likes") as? Int ?? 0), for: .normal)
        if let likedByDict = self.documents[indexPath.row].get("likedBy") as? [String: Bool],
           let likedByUID = likedByDict[Auth.auth().currentUser!.uid] ,likedByUID == true{
            if let image = UIImage(systemName: "heart.fill") {
                let whiteImage = image.withTintColor(.systemPink, renderingMode: .alwaysOriginal)
                heartbutton.setImage(whiteImage, for: .normal)
                heartbutton.imageView?.contentMode = .scaleAspectFit
                heartbutton.isSelected = true
                let inset: CGFloat = 2
                heartbutton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
                heartbutton.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
                heartbutton.frame = CGRect(x: screenWidth/15 + screenWidth/6 - 30, y:0, width: screenWidth/4, height: screenWidth/10)
            }
        } else {
            if let image = UIImage(systemName: "heart") {
                let whiteImage = image.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
                heartbutton.setImage(whiteImage, for: .normal)
                heartbutton.imageView?.contentMode = .scaleAspectFit
                let inset: CGFloat = 2
                heartbutton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
                heartbutton.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
                heartbutton.frame = CGRect(x: screenWidth/15 + screenWidth/6 - 30, y:0, width: screenWidth/4, height: screenWidth/10)
            }
        }
        if(selected && self.documents[indexPath.row].documentID == topdocument.documentID){
            if let titlenum = self.documents[indexPath.row].get("likes") as? Int {
                var likes : Int!
                heartbutton.isSelected.toggle()
                if heartbutton.isSelected {
                    if let filledImage = UIImage(systemName: "heart.fill") {
                        let pinkImage = filledImage.withTintColor(.systemPink, renderingMode: .alwaysOriginal)
                        heartbutton.setImage(pinkImage, for: .selected)
                    }
                    likes = titlenum + 1
                    heartbutton.setTitle(String(likes), for: .normal)
                } else {
                    if let emptyImage = UIImage(systemName: "heart") {
                        let grayImage = emptyImage.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
                        heartbutton.setImage(grayImage, for: .normal)
                    }
                    likes = titlenum - 1
                    heartbutton.setTitle(String(likes), for: .normal)
                }
            }
        }
        heartbutton.setTitleColor(.darkGray, for: .normal)
        if(self.documents[indexPath.row].documentID == rootdocumentID){
            if(self.from == "main"){
                heartbutton.addTarget(self, action: #selector(heartButtonTapped2(_:)), for: .touchUpInside)
            }else{
                heartbutton.addTarget(self, action: #selector(heartButtonTapped3(_:)), for: .touchUpInside)
            }
        }else{
            heartbutton.addTarget(self, action: #selector(heartButtonTapped(_:)), for: .touchUpInside)
        }
        container.addSubview(heartbutton)
        
    }
    
    
    func setupwork(cell:UITableViewCell,indexPath:IndexPath){
        
//        let reportbutton = UIButton()
//        reportbutton.frame = CGRect(x: screenWidth*14/15 - 20, y: screenWidth/20  - 10, width: 30, height: 30)
//        let reportimage = UIImageView(image: UIImage(systemName: "ellipsis"))
//        reportimage.frame = CGRect(x: 0, y: 0, width: 25, height: 7)
//        reportimage.center = CGPoint(x: 15, y: 15)
//        reportimage.tintColor = .gray
//        reportbutton.addSubview(reportimage)
//        reportbutton.tag = indexPath.row
//        //        reportbutton.backgroundColor = .red
//        if(self.documents[indexPath.row].get("uid") as! String == Auth.auth().currentUser!.uid){
//            reportbutton.addTarget(self,action: #selector(deletepost),
//                                   for: UIControl.Event.touchUpInside)
//        }else{
//            reportbutton.addTarget(self,action: #selector(report),
//                                   for: UIControl.Event.touchUpInside)
//        }
//        cell.contentView.addSubview(reportbutton)
        
        if(imageviews.keys.contains(self.documents[indexPath.row].documentID) == true){
            if let imageview = self.imageviews[self.documents[indexPath.row].documentID],let cointext = self.cointexts[self.documents[indexPath.row].documentID]{
                cell.contentView.addSubview(imageview)
                cell.contentView.addSubview(cointext)
                return
            }
        }
        
        
        
        let posttext = UILabel()
        posttext.text = (self.documents[indexPath.row].get("posttext") as? String)!
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        
        let imageView = UIImageView(frame: CGRect(x:screenWidth/15, y:screenWidth*0.1 + 20 + rect2.height + screenWidth/15 + 20, width: screenWidth*13/15, height: screenWidth*13/15*4/3))
        
        //        let cointext = UILabel()
        //        if(String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) == "0"){
        //            cointext.text = "FREE"
        //        }else{
        //            cointext.text = String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) + " coin"
        //        }
        //        cointext.frame = CGRect(x: screenWidth/15, y:rect2.height + screenWidth/15 + 30 + screenWidth*13/15*4/3, width: screenWidth*13/15, height: screenWidth/10)
        //        cointext.textAlignment = .right
        //        cointext.numberOfLines = 0
        //        cointext.textColor = posttexttextColor
        //        cell.contentView.addSubview(cointext)
        //        self.cointexts[self.documents[indexPath.row].documentID] = cointext
        let container = UIView()
        container.frame = CGRect(x: 0, y:screenWidth*0.1 + 20 + rect2.height + screenWidth/15 + 30 + screenWidth*13/15*4/3, width: screenWidth, height: screenWidth/10)
        let button = UIButton(type: .system)
        if(String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) == "0"){
            button.setTitle("FREE", for: .normal)
        }else{
            button.setTitle(String((self.documents[indexPath.row].get("coin") as? Int) ?? 0), for: .normal)
            self.coins[self.documents[indexPath.row].documentID] = self.documents[indexPath.row].get("coin") as? Int
            if let image = UIImage(systemName: "c.circle") {
                let whiteImage = image.withTintColor(.white, renderingMode: .alwaysOriginal)
                button.setImage(whiteImage, for: .normal)
                button.imageView?.contentMode = .scaleAspectFit
                let inset: CGFloat = 2
                button.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
                button.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
            }
        }
        button.setTitleColor(.white, for: .normal)
        //        button.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
        button.contentHorizontalAlignment = .right
        var ispurchased = false
        if(self.purchaselist.contains(self.documents[indexPath.row].documentID) || (self.documents[indexPath.row].get("uid") as! String == Auth.auth().currentUser?.uid && String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) != "0")){
            button.frame = CGRect(x: screenWidth/15, y:0, width: screenWidth*12/15 - 10, height: screenWidth/10)
            let checkImageView = UIImageView()
            let image = UIImage(named:"check")
            checkImageView.image = image
            checkImageView.frame = CGRect(x: screenWidth*13/15, y:screenWidth/45, width: screenWidth/15 - screenWidth/45, height: screenWidth/15 - screenWidth/45)
            container.addSubview(checkImageView)
            ispurchased = true
        }else{
            button.frame = CGRect(x: screenWidth/15, y:0, width: screenWidth*13/15 - 10, height: screenWidth/10)
        }
        container.addSubview(button)
        cell.contentView.addSubview(container)
        self.cointexts[self.documents[indexPath.row].documentID] = container
        
        imageView.contentMode = .scaleAspectFit
        imageView.tag = indexPath.row
        imageView.layer.cornerRadius = screenWidth*0.05
        imageView.clipsToBounds = true
        var tap = UITapGestureRecognizer(target: self, action: #selector(self.purchasework(_:)))
        if(String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) == "0" || ispurchased == true){
            tap = UITapGestureRecognizer(target: self, action: #selector(self.gowork(_:)))
        }
        tap.delegate = self
        tap.numberOfTapsRequired = 1
        imageView.addGestureRecognizer(tap)
        imageView.isUserInteractionEnabled = true
        cell.contentView.addSubview(imageView)
        DispatchQueue.global().async{ [self] in
            var data = Data()
            do{
                data = try Data(contentsOf: URL(string: self.documents[indexPath.row].get("thumbnail") as! String)!)
                DispatchQueue.main.async{
                    let image = UIImage(data: data)!
                    imageView.image = image
                    self.imageviews[self.documents[indexPath.row].documentID] = imageView
                }
            }catch{
            }
        }
        
        let commentbutton = UIButton(type: .system)
        commentbutton.setTitle(String(self.documents[indexPath.row].get("message") as? Int ?? 0) , for: .normal)
        let inset: CGFloat = 2
        if let image = UIImage(systemName: "message") {
            let whiteImage = image.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
            commentbutton.setImage(whiteImage, for: .normal)
            commentbutton.imageView?.contentMode = .scaleAspectFit
            let inset: CGFloat = 2
            commentbutton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
            commentbutton.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
            commentbutton.frame = CGRect(x: screenWidth/15 - 30, y:0, width: screenWidth/4, height: screenWidth/10)
        }
        commentbutton.setTitleColor(.darkGray, for: .normal)
        container.addSubview(commentbutton)
        let heartbutton = UIButton(type: .custom)
        heartbutton.setTitle(String(self.documents[indexPath.row].get("likes") as? Int ?? 0), for: .normal)
        if let likedByDict = self.documents[indexPath.row].get("likedBy") as? [String: Bool],
           let likedByUID = likedByDict[Auth.auth().currentUser!.uid] ,likedByUID == true{
            if let image = UIImage(systemName: "heart.fill") {
                let whiteImage = image.withTintColor(.systemPink, renderingMode: .alwaysOriginal)
                heartbutton.setImage(whiteImage, for: .normal)
                heartbutton.imageView?.contentMode = .scaleAspectFit
                heartbutton.isSelected = true
                let inset: CGFloat = 2
                heartbutton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
                heartbutton.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
                heartbutton.frame = CGRect(x: screenWidth/15 + screenWidth/6 - 30, y:0, width: screenWidth/4, height: screenWidth/10)
            }
        } else {
            if let image = UIImage(systemName: "heart") {
                let whiteImage = image.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
                heartbutton.setImage(whiteImage, for: .normal)
                heartbutton.imageView?.contentMode = .scaleAspectFit
                let inset: CGFloat = 2
                heartbutton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
                heartbutton.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
                heartbutton.frame = CGRect(x: screenWidth/15 + screenWidth/6 - 30, y:0, width: screenWidth/4, height: screenWidth/10)
            }
        }
        if(selected && self.documents[indexPath.row].documentID == topdocument.documentID){
            if let titlenum = self.documents[indexPath.row].get("likes") as? Int {
                var likes : Int!
                heartbutton.isSelected.toggle()
                if heartbutton.isSelected {
                    if let filledImage = UIImage(systemName: "heart.fill") {
                        let pinkImage = filledImage.withTintColor(.systemPink, renderingMode: .alwaysOriginal)
                        heartbutton.setImage(pinkImage, for: .selected)
                    }
                    likes = titlenum + 1
                    heartbutton.setTitle(String(likes), for: .normal)
                } else {
                    if let emptyImage = UIImage(systemName: "heart") {
                        let grayImage = emptyImage.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
                        heartbutton.setImage(grayImage, for: .normal)
                    }
                    likes = titlenum - 1
                    heartbutton.setTitle(String(likes), for: .normal)
                }
            }
        }
        heartbutton.setTitleColor(.darkGray, for: .normal)
        if(self.documents[indexPath.row].documentID == rootdocumentID){
            if(self.from == "main"){
                heartbutton.addTarget(self, action: #selector(heartButtonTapped2(_:)), for: .touchUpInside)
            }else{
                heartbutton.addTarget(self, action: #selector(heartButtonTapped3(_:)), for: .touchUpInside)
            }
        }else{
            heartbutton.addTarget(self, action: #selector(heartButtonTapped(_:)), for: .touchUpInside)
        }
        container.addSubview(heartbutton)
        
        
    }


// セクションの個数を返す
func numberOfSections(in tableView: UITableView) -> Int {
    return 1
}

// セクションごとにセルの個数を返す
func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    
    
    return self.documents.count
}

// セルの中身を返す
func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    
    
    let cell = tableView.dequeueReusableCell(withIdentifier: "Default", for: indexPath)
    for subview in cell.contentView.subviews{
        subview.removeFromSuperview()
    }
    
    
    
    cell.textLabel?.textColor = self.subcolor
    cell.backgroundColor = .clear
    
    self.view.bringSubviewToFront(keyboardview)
    setuptextelse(cell: cell, indexPath: indexPath)
    switch self.documents[indexPath.row].get("type") as! String{
    case "post":
        if(self.documents[indexPath.row].data().keys.contains("imageurl0") == true||self.documents[indexPath.row].data().keys.contains("movieurl") == true){
            let postpagecontrol = UIPageControl()
            setuppagecontroll(postpagecontrol:postpagecontrol,indexPath: indexPath, cell: cell)
            self.postpagecontrols[indexPath.row] = postpagecontrol
            if(scrollviews.keys.contains(self.documents[indexPath.row].documentID) == false){
                let postscrollview = UIScrollView()
                postscrollview.tag = indexPath.row
                setuppostscroll(postscrollview:postscrollview,indexPath: indexPath, cell: cell)
                setcommentlike(indexPath: indexPath,cell: cell,hasscroll: true)
                if(self.documents[indexPath.row].data().keys.contains("imageurl0") == true){
                    setimage(indexPath: indexPath, postscrollview: postscrollview)
                }
                if(self.documents[indexPath.row].data().keys.contains("movieurl") == true){
                    setupmovie(indexPath:indexPath,postscrollview:postscrollview)
                }
            }else{
                scrollviews[self.documents[indexPath.row].documentID]?.tag = indexPath.row
                cell.contentView.addSubview(scrollviews[self.documents[indexPath.row].documentID]!)
                cell.contentView.addSubview(cointexts[self.documents[indexPath.row].documentID]!)
            }
        }else{
            if(cointexts.keys.contains(self.documents[indexPath.row].documentID) == true){
                cell.contentView.addSubview(cointexts[self.documents[indexPath.row].documentID]!)
            }else{
                setcommentlike(indexPath: indexPath,cell: cell,hasscroll: false)
            }
            
        }
    case "video":
        setupvideo(cell: cell, indexPath: indexPath)
    case "work":
        setupwork(cell: cell, indexPath: indexPath)
    case "chat":
        if(cointexts.keys.contains(self.documents[indexPath.row].documentID) == true){
            cell.contentView.addSubview(cointexts[self.documents[indexPath.row].documentID]!)
        }else{
            setcommentlike(indexPath: indexPath,cell: cell,hasscroll: false)
        }
    default: break
        
    }
    
    
    return cell
}

// セルの高さを返す
func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
    var height:CGFloat = 0.0;
    height = cellheight(indexPath:indexPath)
    
    
    return height
    
}

}


extension replyviewcontroller: UITableViewDelegate {
    
    // セルがタップされたときの処理を書く
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        self.view.endEditing(true)
        
        return
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        self.view.bringSubviewToFront(keyboardview)
        if(!fromkeyboardshow){
            self.view.endEditing(true)
        }
    }
    
    
}


extension replyviewcontroller: UITextViewDelegate {
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let existingLines = textView.text.components(separatedBy: .newlines)//既に存在する改行数
        let newLines = text.components(separatedBy: .newlines)//新規改行数
        let linesAfterChange = existingLines.count + newLines.count - 1 //最終改行数。-1は編集したら必ず1改行としてカウントされるから。
        return linesAfterChange <= 10 && textView.text.count + (text.count - range.length) <= maxWordCount
    }
    
    func textViewDidChange(_ textView: UITextView) {
        if let text = textView.text{
            posttext = text
        }
        let existingLines = textView.text.components(separatedBy: .newlines)//既に存在する改行数
        if existingLines.count <= 10 {
            self.wordCountLabel.text = "\(maxWordCount - textView.text.count)"
        }
        self.fitssize = self.a3posttext.sizeThatFits(CGSize(width: screenWidth*11/15, height: screenWidth*0.09))
        
        if(self.fitssize.height < screenWidth/3){
            
            self.a3posttext.frame = CGRect(x:screenWidth/15, y:10, width: screenWidth*11/15, height: self.fitssize.height)
            self.keyboardview.frame.origin.y = self.gapHeight - self.fitssize.height + screenHeight*0.05
            
        }else{
            self.a3posttext.frame = CGRect(x:screenWidth/15, y:10, width: screenWidth*11/15, height: screenWidth/3)
            self.keyboardview.frame.origin.y = self.gapHeight - screenWidth/3 + screenHeight*0.05
        }
        
    }
    
    
    
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == placeholder {
            textView.text = nil
            textView.textColor = .white
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.textColor = .darkGray
            textView.text = placeholder
        }
    }
    
}
