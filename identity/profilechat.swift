//
//  profilechat.swift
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


private var myTabBar2:UITabBar!

class profilechat: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate,UITabBarDelegate, UIGestureRecognizerDelegate{
    
    
    var postdate : Date!
    var image0 = UIImage()
    let imagePicker = UIImagePickerController()
    var profilebutton = UIButton()
    let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
    let followtext = UIButton()
    let comnitytext = UIButton()
    let comnitiertext = UIButton()
    let profilename = UILabel()
    let member = UIButton()
    let follow = UIButton()
    let maintableview = UITableView()
    let mainView = UIView()
    let whatiam = UILabel()
    var cellheight : [String : CGFloat] = [:]
    var videonum: [Int: Int] = [:]
    var profilebuttons : [String : UIButton] = [:]
    var images : [String : UIImage] = [:]
    var profilenames : [String : String] = [:]
    var posttexts  : [String : UILabel] = [:]
    var imageviews : [String : UIImageView] = [:]
    var cointexts  : [String : UIView] = [:]
    var Userimage : [String : UIImage] = [:]
    var Username : [String : String] = [:]
    var rect = CGSize(width: 0, height: 0)
    var rect5 = CGSize(width: 0, height: 0)
    var checkpost = 0;
    var rect0 = CGSize(width: 0, height: 0)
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
    var superchatfield = UITextField()
    var posttext = ""
    var asset : [String:AVURLAsset] = [:]
    //    var asset2 : [AVURLAsset] = []
    var cgImages : [CGImage] = []
    //    var cgImages : [CGImage] = []
    var playerItem : AVPlayerItem!
    var videoPlayer = AVPlayer()
    let capturingTime: CMTime = CMTimeMakeWithSeconds(Float64(0), preferredTimescale: 1)
    var tagcount: Int = 0
    var videocount: Int = 0
    var maxWordCount: Int = 300 //最大文字数
    var wordCountLabel = UILabel()
    var fitssize : CGSize!
    let placeholder = "テキストを入力"
    let keyboardview = UIView()
    var isShown = false
    var keyboardPositionY : CGFloat!
    var tap1: UITapGestureRecognizer!
    var preuidname = ""
    var preuidimagepath = ""
    var preuidwhatiam = ""
    var preuidimage = UIImage()
    let hideview = UIView()
    let hideviewtext = UILabel()
    var ismember = false
    let sectionView = UIView(frame: CGRect(x: 0, y: 0, width: screenWidth, height: tabbarheight))
    var scrollBeginingPoint: CGFloat!
    var beginsectionviewpoint: CGFloat!
    var publicview : profilepublic! = nil
    var memberview : profilemember! = nil
    var stopsectionviewpoint : CGFloat!
    var gapHeight = screenHeight*0.75
    var fromkeyboardshow = false
    var documents = Array<QueryDocumentSnapshot>()
    var idtocell : [String:UITableViewCell] = [:]
    var idtoint  : [String:Int] = [:]
    var idnumber = 0
    var profileviewcontroller : profileViewController!
    var lastDocumentSnapshot: DocumentSnapshot? = nil
    var firstDocumentSnapshot: DocumentSnapshot? = nil
    let batchSize: Int = 10
    var Allquery: Query!
    var Allquery2: Query!
    var isFetchingMoreData = false
    var isAllDataFetched = false
    var blocklist : [String] = []
    var selectedchat: String!
    let superchatview = UIView()
    var issuperchat = false
    
    init(parentview:profileViewController,selectedchat:String){
        super.init(nibName: nil, bundle: nil)
        self.profileviewcontroller = parentview
        self.selectedchat = selectedchat
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        // viewDidLoadなどで監視を設定
        tap1 = UITapGestureRecognizer(target: self, action: #selector(self.close(_:)))
        a3posttext.resignFirstResponder()
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow2(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide2(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        
        
        
        view.backgroundColor = mainColor
        setupmaintableview()
        postdatafromfirebase()
        
        
        //        self.view.addSubview(self.maintableview)
        self.setupposttext()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    
    
    
    
    func postdatafromfirebase(){
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("block").document("block").getDocument(){ [self] (document , error) in
            if error != nil {
                return
            }else{
                if let document = document,document.exists {
                    if let block = document.data(){
                        blocklist = block.filter { $0.value as! Bool }.map { $0.key }
                    }
                }
                if !blocklist.isEmpty {
                    self.Allquery = Firestore.firestore().collection("users").document(preUID).collection(selectedchat).order(by :"date",descending: true)
                    self.Allquery2 = Firestore.firestore().collection("users").document(preUID).collection(selectedchat).order(by :"date")
                    self.Allquery.limit(to: self.batchSize).getDocuments(){ [self]  (posts , error) in
                        
                        if error != nil {
                            
                            return
                        }else{
                            guard let posts = posts else{return}
                            let filteredDocuments = posts.documents.filter { !blocklist.contains($0.data()["uid"] as? String ?? "") }

                            self.documents.append(contentsOf: filteredDocuments)
                            if let first = posts.documents.first{
                                self.firstDocumentSnapshot = first
                            }
                            if let lastDocument = posts.documents.last {
                                self.lastDocumentSnapshot = lastDocument
                            }
                            maintableview.reloadData()
                        }
                    }
                }else{
                    self.Allquery = Firestore.firestore().collection("users").document(preUID).collection(selectedchat).order(by :"date",descending: true)
                    self.Allquery2 = Firestore.firestore().collection("users").document(preUID).collection(selectedchat).order(by :"date")
                    self.Allquery.limit(to: self.batchSize).getDocuments(){ [self]  (posts , error) in
                        
                        if error != nil {
                            
                            return
                        }else{
                            guard let posts = posts else{return}
                            self.documents.append(contentsOf: posts.documents)
                            if let first = posts.documents.first{
                                self.firstDocumentSnapshot = first
                            }
                            if let lastDocument = posts.documents.last {
                                self.lastDocumentSnapshot = lastDocument
                            }
                            maintableview.reloadData()
                        }
                    }
                }
                
                
            }
        }

    }
    
    func moredata() {
        DispatchQueue.global().async { [self] in
            do {
                if self.isAllDataFetched {
                    return
                }
                guard let Allquery = Allquery else { return }
                guard let lastDocumentSnapshot = lastDocumentSnapshot else { return }
                Allquery.start(afterDocument: lastDocumentSnapshot).limit(to: self.batchSize).getDocuments() { [self] (posts, error) in
                    if let error = error {
                        print("Error fetching home posts: \(error.localizedDescription)")
                        return
                    }
                    guard let posts = posts else { return }
                    let filteredDocuments = posts.documents.filter { !blocklist.contains($0.data()["uid"] as? String ?? "") }
                    if posts.documents.isEmpty {
                        self.isAllDataFetched = true
                        return
                    }
                    
                    if let lastDocument = posts.documents.last {
                        self.documents.append(contentsOf: filteredDocuments)
                        self.lastDocumentSnapshot = lastDocument
                    }
                    
                    isFetchingMoreData = false
                    maintableview.reloadData()
                    
                }
            } catch {
                print("Error fetching home posts: \(error.localizedDescription)")
            }
        }
    }
    
    func moredata2() {
        DispatchQueue.global().async { [self] in
            do {
                guard let Allquery2 = Allquery2 else { return }
                guard let firstDocumentSnapshot = firstDocumentSnapshot else { return }
                Allquery2.start(afterDocument: firstDocumentSnapshot).limit(to: self.batchSize).getDocuments() { [self] (posts, error) in
                    if let error = error {
                        print("Error fetching home posts: \(error.localizedDescription)")
                        return
                    }
                    print("data2")
                    guard let posts = posts else { return }
                    let filteredDocuments = posts.documents.filter { !blocklist.contains($0.data()["uid"] as? String ?? "") }
                    if posts.documents.isEmpty {
                        return
                    }
                    print("data2")
                    if let lastDocument = posts.documents.last {
                        self.firstDocumentSnapshot = lastDocument
                    }
                    print("data2")
                    for document in filteredDocuments{
                        self.documents.insert(document, at: 0)
                    }
                    maintableview.reloadData()
                    
                }
            } catch {
                print("Error fetching home posts: \(error.localizedDescription)")
            }
        }
    }
    
    func setupmaintableview(){
        maintableview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        maintableview.dataSource = self
        maintableview.delegate = self
        maintableview.tag = -1
        maintableview.backgroundColor = .clear
        maintableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        maintableview.contentInset = UIEdgeInsets(top: 0,left: 0, bottom: screenWidth/2,right: 0)
        self.mainView.frame = CGRect(x: 0, y: 0, width: profileviewcontroller.mainView.frame.width, height: profileviewcontroller.mainView.frame.height)
        maintableview.tableHeaderView = self.mainView
        self.mainView.isHidden = true
        self.mainView.isUserInteractionEnabled = false
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(close(_:)))
        tapGesture.cancelsTouchesInView = false // 他のジェスチャーに影響を与えないようにする
        maintableview.addGestureRecognizer(tapGesture)
        view.addSubview(maintableview)
        
    }
    
    func setupposttext(){
        a3posttext.resignFirstResponder()
        a3posttext.frame = CGRect(x:60, y:10, width: screenWidth*11/15 - 10, height: 40)
        a3posttext.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        a3posttext.delegate = self
        a3posttext.textColor = .white
        a3posttext.autocorrectionType = .yes
        a3posttext.keyboardType = .default
        a3posttext.returnKeyType = .default
        a3posttext.autocorrectionType = .no
        a3posttext.backgroundColor = UIColor(red: 20/255, green: 20/255, blue: 20/255, alpha: 1)
        a3posttext.delegate = self
        a3posttext.isHidden = true
        a3posttext.text = placeholder
        a3posttext.textColor = .darkGray
        keyboardview.isHidden = true
        a3posttext.isUserInteractionEnabled = false
        a3posttext.layer.cornerRadius = 15
        keyboardview.isUserInteractionEnabled = false
        a3posttext.textContainerInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 0)

        
        keyboardview.frame = CGRect(x:0, y:screenHeight*0.73, width: screenWidth, height: screenHeight)
        keyboardview.backgroundColor = .black
        keyboardview.addSubview(a3posttext)
        self.view.addSubview(keyboardview)
        self.view.bringSubviewToFront(keyboardview)
        
        let send = UIButton()
        send.frame = CGRect(x:60 + screenWidth*11/15, y:17.5, width: 30, height: 25)
        send.setImage(UIImage(systemName: "paperplane.fill"), for: .normal)
        send.addTarget(self, action:#selector(chat(_:)), for: .touchUpInside)
        send.contentHorizontalAlignment = .fill
        send.contentVerticalAlignment = .fill
        keyboardview.addSubview(send)
        
        let superchatbutton = UIButton()
        superchatbutton.frame = CGRect(x:15, y:15, width: 30, height: 30)
        if let image = UIImage(systemName: "banknote"){
            let whiteImage = image.withTintColor(UIColor(white: 1, alpha: 0.8), renderingMode: .alwaysOriginal)
            superchatbutton.setImage(whiteImage, for: .normal)
            superchatbutton.imageView?.contentMode = .scaleAspectFit
            superchatbutton.contentHorizontalAlignment = .fill
            superchatbutton.contentVerticalAlignment = .fill
        }
        
        superchatbutton.addTarget(self, action:#selector(showsuperchat(_:)), for: .touchUpInside)
        keyboardview.addSubview(superchatbutton)
        

        superchatview.frame = CGRect(x:0, y:screenHeight*0.73 - 50, width: screenWidth, height: 50)
        superchatview.backgroundColor = .systemBlue
        superchatview.isHidden = true
        superchatfield.isHidden = true
        self.view.addSubview(superchatview)
        
        let superchatcoin = UIButton()
        superchatcoin.frame = CGRect(x:20, y:15, width: 20, height: 20)
        if let image = UIImage(systemName: "c.circle"){
            let whiteImage = image.withTintColor(.white, renderingMode: .alwaysOriginal)
            superchatcoin.setImage(whiteImage, for: .normal)
            superchatcoin.imageView?.contentMode = .scaleAspectFit
            superchatbutton.contentHorizontalAlignment = .fill
            superchatbutton.contentVerticalAlignment = .fill
        }
        superchatview.addSubview(superchatcoin)
        
        let superchatcancel = UIButton()
        superchatcancel.frame = CGRect(x:60 + screenWidth*11/15 + 5, y:15, width: 20, height: 20)
        if let image = UIImage(systemName: "multiply"){
            let whiteImage = image.withTintColor(.white, renderingMode: .alwaysOriginal)
            superchatcancel.setImage(whiteImage, for: .normal)
            superchatcancel.imageView?.contentMode = .scaleAspectFit
            superchatbutton.contentHorizontalAlignment = .fill
            superchatbutton.contentVerticalAlignment = .fill
        }
        superchatcancel.addTarget(self, action:#selector(hidesuperchat(_:)), for: .touchUpInside)
        superchatview.addSubview(superchatcancel)
        
        superchatfield.resignFirstResponder()
        superchatfield.frame = CGRect(x:60, y:10, width: screenWidth*11/15 - 10, height: 30)
        superchatfield.attributedPlaceholder = NSAttributedString(string: "スーパーチャットを送る", attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
        superchatfield.keyboardType = .numberPad
        superchatfield.font = UIFont.systemFont(ofSize: 16)
        superchatfield.backgroundColor = UIColor.white
        superchatfield.textColor = UIColor.black
        superchatfield.textAlignment = .left
        superchatfield.borderStyle = .roundedRect
        superchatfield.clearButtonMode = .whileEditing
        superchatfield.returnKeyType = .done
        superchatfield.delegate = self
        superchatview.addSubview(superchatfield)
    }
    
    
    
    
    
    
    
    
    //    @objc func govideo(_ sender: UITapGestureRecognizer){
    //        if(checkpost==0){
    //            self.playerItem = AVPlayerItem(asset: self.asset[sender.view!.tag]!)
    //        }else{
    //            self.playerItem = AVPlayerItem(asset: self.asset2[sender.view!.tag]!)
    //        }
    //        self.videoPlayer = AVPlayer(playerItem: playerItem)
    //        let playerView = AVPlayerViewController()
    //        playerView.player = self.videoPlayer
    //        self.present(playerView, animated: true)
    //    }
    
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
    
    func superchatalert(){
        let alert = UIAlertController(title: "情報", message: "スーパーチャットは100コインから可能です", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
            //            self.dismiss(animated: true, completion: nil)
        }
        alert.addAction(ok)
        //ここまで追加
        present(alert, animated: true, completion: nil)
    }
    
    func superchatalert2(){
        let alert = UIAlertController(title: "情報", message: "自分にスーパーチャットは送れません", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
            //            self.dismiss(animated: true, completion: nil)
        }
        alert.addAction(ok)
        //ここまで追加
        present(alert, animated: true, completion: nil)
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
            
            if(selectedchat == "comchat"){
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
    
    @objc func showsuperchat(_ sender : Any) {
        superchatview.isHidden = false
        superchatfield.isHidden = false
        issuperchat = true
    }
    
    @objc func hidesuperchat(_ sender : Any) {
        superchatview.isHidden = true
        superchatfield.isHidden = true
        issuperchat = false
    }
    
    
    @objc func close(_ sender : Any) {
        self.view.endEditing(true)
        
    }
    
//    チャットチャットチャット
    @objc func chat(_ sender : Any){
        var postdata : [String : Any] = [:]
        var issuperchat = self.issuperchat
        if(issuperchat == false){
            if(a3posttext.text! == nil || a3posttext.text! == "" || a3posttext.text! == placeholder){
                self.cantalart()
                return
            }
        }else{
            if(superchatfield.text! == nil || superchatfield.text! == "" || Int(superchatfield.text!) == 0){
                issuperchat = false
                if(a3posttext.text! == nil || a3posttext.text! == "" || a3posttext.text! == placeholder){
                    self.cantalart()
                    return
                }
            }else{
                if(Int(superchatfield.text!) == nil || Int(superchatfield.text!)! < 0 || Int(superchatfield.text!)! > 50000){
                    self.cantalart()
                    return
                }
                if(Int(superchatfield.text!)! < 100){
                    superchatalert()
                    return
                }
//                if(preUID == Auth.auth().currentUser!.uid){
//                    superchatalert2()
//                    return
//                }
            }
        }

        if(a3posttext.text! == nil || a3posttext.text! == placeholder){
            a3posttext.text! = ""
        }
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "com.sample")
        
        monitor.pathUpdateHandler = { path in
            if path.status == .satisfied {
            } else {
                DispatchQueue.main.sync {
                    self.cantalart()
                    return
                }
            }
        }
        
        if(issuperchat == true){
            sendsuperchat()
            return
        }
        
        
        monitor.start(queue: queue)
        let db = Firestore.firestore().collection("users").document(preUID).collection(selectedchat).document()


        if(Int(self.wordCountLabel.text!)! > maxWordCount){
            self.cantalart()
            return
        }
        var release = ""
        if(selectedchat == "comchat"){
            release = "member"
        }else{
            release = "general"
        }

        postdata["posttext"] = self.a3posttext.text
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
                postdata["release"] = release
                postdata["date"] = Timestamp(date: now)
                postdata["uid"] = Auth.auth().currentUser!.uid
                postdata["likes"] = 0
                postdata["coin"] = 0
                postdata["canapp"] = "canapp"
                postdata["comment"] = 0
                postdata["interested"] = []
                postdata["type"] = "chat"
                postdata["score"] = 0
                postdata["impression"] = 0
                let currentTimeStampInSecond = Int64(floor(now.timeIntervalSince1970 * 1000*(-1)))
                db.setData(postdata){ [self] error in
                    if error != nil {
                        self.cantalart()
                        return
                    }else{
                        addpostnum()
                        commonpopdown.intext.text = "投稿が完了しました"
                        commonpopdown.popdown()
                        moredata2()
                        if(firstDocumentSnapshot == nil){
                            postdatafromfirebase()
                        }
                        self.maintableview.reloadData()
                    }
                }

                
//
            }
        })
        a3posttext.text = ""
        a3posttext.frame = CGRect(x:60, y:10, width: screenWidth*11/15 - 10, height: 40)
        a3posttext.resignFirstResponder()
    }
    
    func sendsuperchat(){
        var release = ""
        if(selectedchat == "comchat"){
            release = "member"
        }else{
            release = "general"
        }
        
        if let navigationController = profileviewcontroller.navigationController {
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let viewController = storyBoard.instantiateViewController(withIdentifier: "sendsuperchat") as! sendsuperchat
            viewController.parentviewcontroller = self
            viewController.release = release
            viewController.uid = preUID
            viewController.posttext = a3posttext.text!
            viewController.modalPresentationStyle = .fullScreen
            viewController.pricenum = CGFloat(Int(superchatfield.text!)!)
            navigationController.isNavigationBarHidden = true
            navigationController.pushViewController(viewController, animated: false)
        }
            
    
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
        if sender.isSelected {
            if let filledImage = UIImage(systemName: "heart.fill") {
                let pinkImage = filledImage.withTintColor(.systemPink, renderingMode: .alwaysOriginal)
                sender.setImage(pinkImage, for: .selected)
            }
            likes = titlenum + 1
            sender.setTitle(String(likes), for: .normal)
        } else {
            if let emptyImage = UIImage(systemName: "heart") {
                let grayImage = emptyImage.withTintColor(.darkGray, renderingMode: .alwaysOriginal)
                sender.setImage(grayImage, for: .normal)
            }
            likes = titlenum - 1
            sender.setTitle(String(likes), for: .normal)
        }
        let selected = sender.isSelected
        let db = Firestore.firestore()
//        let documentRef = db.collection("home").document(self.documents[indexPath.row].documentID)
        let documentRef2 = db.collection("users").document(uid).collection(selectedchat).document(self.documents[indexPath.row].documentID)
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            do{
                let document2: DocumentSnapshot = try transaction.getDocument(documentRef2)
                guard var newlikes = document2.get("likes") as? Int else{
                    return
                }
                if(selected){
                    newlikes = newlikes + 1
                }else{
                    newlikes = newlikes - 1
                }
                transaction.updateData(["likes": newlikes], forDocument: documentRef2)
                var likedBy = document2.get("likedBy") as? [String: Bool] ?? [:]
                likedBy[Auth.auth().currentUser!.uid] = selected
                transaction.updateData(["likedBy": likedBy], forDocument: documentRef2)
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
    
    
//    override func viewWillAppear(_ animated: Bool) {
//        super.viewWillAppear(animated)
//        isShown = false
//        self.keyboardview.frame.origin.y = screenHeight*0.73
//        self.a3posttext.frame = CGRect(x:60, y:10, width: screenWidth*11/15 - 10, height: 40)
//        superchatview.frame.origin.y = screenHeight*0.73 - 50
//        
//    }

    
    @objc func keyboardWillShow2(_ notification: NSNotification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }
        
        // キーボードの高さを取得
        let keyboardHeight = keyboardFrame.size.height
        
//        if !isShown {
            isShown = true
            fromkeyboardshow = true
            
            self.fitssize = self.a3posttext.sizeThatFits(CGSize(width: screenWidth * 11 / 15 - 10, height: 40))
            self.a3posttext.frame = CGRect(x: 60, y: 10, width: screenWidth * 11 / 15 - 10, height: 40)
            
            self.gapHeight = screenHeight * 0.75 - keyboardHeight
            self.maintableview.contentOffset.y += self.profileviewcontroller.mainView.frame.height
            
            UIView.animate(withDuration: 0.3) {
                self.keyboardview.frame.origin.y = self.gapHeight - self.a3posttext.frame.height + screenHeight * 0.05
                self.superchatview.frame.origin.y = self.keyboardview.frame.origin.y - 50
            }
            
//         }
    }

    
    @objc func keyboardWillHide2(_ notification: NSNotification) {
//        if(isShown == true){
            isShown = false
            self.keyboardview.frame.origin.y = screenHeight*0.73
            self.a3posttext.frame = CGRect(x:60, y:10, width: screenWidth*11/15 - 10, height: 40)
            superchatview.frame.origin.y = screenHeight*0.73 - 50
//        }
    }
    
    @objc func report(_ sender : UIButton){
        let alert = UIAlertController(title: "報告", message: "", preferredStyle: .actionSheet)//←ここを変更
        let report = UIAlertAction(title: "この投稿を報告する", style: .destructive) { [self] (action) in
            
            Firestore.firestore().collection("report").document().setData(
                [   "reporteduid" :documents[sender.tag].get("uid") as! String,
                    "wayuid":documents[sender.tag].get("uid") as! String,
                    "waycollection" : selectedchat,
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
                let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("block").document("block")
                db.setData(
                    [documents[sender.tag].get("uid") as! String : true],
                    merge: true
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
            let alert: UIAlertController = UIAlertController(title: "アラート表示", message: "この投稿を削除してもよろしいですか？※スーパーチャットの場合、返金はされません", preferredStyle:  UIAlertController.Style.alert)
            
            let defaultAction: UIAlertAction = UIAlertAction(title: "削除", style: UIAlertAction.Style.destructive, handler:{
                (action: UIAlertAction!) -> Void in
                let fileURLsToDelete = self.documents[sender.tag].data().values
                let stringValues = fileURLsToDelete.compactMap { $0 as? String }
                guard let uid = self.documents[sender.tag].data()["uid"] as? String else{
                    return
                }
                let db4 = Firestore.firestore().collection("users").document(uid).collection(selectedchat).document(self.documents[sender.tag].documentID).collection("reply")
//                if let comment = self.documents[sender.tag].data()["comment"] as? Int,comment > 0{
                    let batch = Firestore.firestore().batch()
                    db4.getDocuments { (querySnapshot, error) in
                        if let error = error {
                            print("Error getting documents: \(error)")
                        } else {
                            for document in querySnapshot!.documents {
                                batch.deleteDocument(document.reference)
                            }
                            batch.commit { (error) in
                                if let error = error {
                                    print("Error committing batch: \(error)")
                                } else {
                                    print("Batch delete successful")
                                }
                            }
                        }
                    }
//                }
                    Firestore.firestore().collection("users").document(uid).collection(selectedchat).document(self.documents[sender.tag].documentID).delete(){_ in
                        subpostnum()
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
    
    
    func subpostnum() {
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
            if(selectedchat == "comchat"){
                if let memberchatnum = document.data()?["memberchatnum"] as? Int {
                    if(memberchatnum != 0){
                        updateData["memberchatnum"] = memberchatnum - 1
                    }else{
                        updateData["memberchatnum"] = 0
                    }
                }
            }else{
                if let publicchatnum = document.data()?["publicchatnum"] as? Int {
                    if(publicchatnum != 0){
                        updateData["publicchatnum"] = publicchatnum - 1
                    }else{
                        updateData["publicchatnum"] = 0
                    }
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
    
//    func addpostnum() {
//        guard let userId = Auth.auth().currentUser?.uid else {
//            print("User not logged in")
//            return
//        }
//
//        let userDocRef = Firestore.firestore().collection("users").document(preUID)
//
//        userDocRef.getDocument { (document: DocumentSnapshot?, error: Error?) in
//            if let error = error {
//                print("Error getting document: \(error)")
//                return
//            }
//
//            guard let document = document, document.exists else {
//                return
//            }
//
//            // ドキュメントが存在する場合
//            var updateData: [String: Any] = [:]
//
//            if let memberchatnum = document.data()?["memberchatnum"] as? Int {
//                updateData["memberchatnum"] = memberchatnum + 1
//            } else {
//                updateData["memberchatnum"] = 1
//            }
//            
//
//            // データを更新
//            userDocRef.updateData(updateData) { error in
//                if let error = error {
//                    print("Error updating document: \(error)")
//                } else {
//                    print("Document successfully updated")
//                }
//            }
//        }
//    }

    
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
extension profilechat: UITableViewDataSource {
    
    func setupdocumentscroll(postpagecontrol:UIPageControl,documentscrollview:UIScrollView,indexPath: IndexPath,cell:UITableViewCell){
        
        let posttext = UILabel()
        posttext.text = documents[indexPath.row].get("posttext") as? String
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        
        documentscrollview.frame = CGRect(x:0, y: screenWidth * 0.2 + 20 + rect2.height, width: screenWidth, height: screenWidth*4/3)
        
        
        documentscrollview.backgroundColor = mainColor
        documentscrollview.contentSize = CGSize(width:screenWidth * CGFloat(documents[indexPath.row].data().count - 3), height:screenWidth*4/3)
        documentscrollview.delegate = self
        documentscrollview.isPagingEnabled = true
        documentscrollview.showsHorizontalScrollIndicator = false
        
        postpagecontrol.frame = CGRect(x:0, y: screenWidth*0.2 + screenWidth*4/3 + 20 + rect2.height, width: screenWidth, height: screenWidth/15)
        
        postpagecontrol.isUserInteractionEnabled = false
        postpagecontrol.numberOfPages = documents[indexPath.row].data().count - 3
        //                        documentscrollview.tag = self.postpagecontrols0.count
        cell.contentView.addSubview(documentscrollview)
        cell.contentView.addSubview(postpagecontrol)
    }
    
    func setimage(indexPath:IndexPath,documentscrollview:UIScrollView){
        
        //    for index in 0 ..< (self.documents[indexPath.row].data().count - 3){
        //        DispatchQueue.global().async{ [self] in
        //                var data = Data()
        //                do{
        //
        //                        data = try Data(contentsOf: URL(string: documents[indexPath.row].get("imageurl" + String(index)) as! String )!)
        //
        //
        //                }catch{
        //                }
        //                DispatchQueue.main.async{
        //                    let image = UIImage(data: data)!
        //                    //                        DispatchQueue.main.sync {
        //                    let imageView = UIImageView(frame: CGRect(x:screenWidth * CGFloat(index), y: 0, width: screenWidth, height: screenWidth*4/3))
        //                    imageView.image = image
        //                    imageView.contentMode = .scaleAspectFit
        //                    documentscrollview.addSubview(imageView)
        //                }
        //            }
        //        }
    }
    
    //    func setupmovie(indexPath:IndexPath,documentscrollview:UIScrollView){
    //
    //        DispatchQueue.global().async{ [self] in
    //            var frameForTimes = [NSValue]()
    //            let assettmp = AVURLAsset(url: URL(string: self.documents[indexPath.row].get("movieurl") as! String )!)
    //            let imageGenerator = AVAssetImageGenerator(asset: assettmp)
    //            imageGenerator.requestedTimeToleranceAfter = CMTime.zero
    //            imageGenerator.requestedTimeToleranceBefore = CMTime.zero
    //            frameForTimes.append(NSValue(time: self.capturingTime))
    //
    //            imageGenerator.appliesPreferredTrackTransform = true
    //            grobalsemaphore.signal()
    //            imageGenerator.generateCGImagesAsynchronously(forTimes: frameForTimes, completionHandler: { [self] requestedTime, image, actualTime, result, error in
    //                DispatchQueue.main.async {
    //                    let imageView = UIImageView(frame: CGRect(x:0, y: 0, width: screenWidth, height: screenWidth*4/3))
    //                    imageView.image = UIImage(cgImage: image!)
    //                    if(checkpost==0){
    //                        self.asset[indexPath.row] = assettmp
    //                        self.videonum[documentscrollview.tag] = indexPath.row
    //                    }else if(checkpost==1){
    //                        self.asset2[indexPath.row] = assettmp
    //                        self.videonum2[documentscrollview.tag] = indexPath.row
    //                    }
    //
    //                    imageView.contentMode = .scaleAspectFit
    //                    let playview = UIImageView()
    //                    playview.image = UIImage(systemName: "play.circle.fill")
    //                    playview.frame = CGRect(x: imageView.frame.size.width/2 - screenWidth/20, y: imageView.frame.size.height/2 - screenWidth/20, width: screenWidth/10, height: screenWidth/10)
    //                    imageView.addSubview(playview)
    //                    playview.tintColor = UIColor(.white)
    //                    documentscrollview.addSubview(imageView)
    //                    let tap = UITapGestureRecognizer(target: self, action: #selector(self.govideo(_:)))
    //                    tap.delegate = self
    //                    tap.numberOfTapsRequired = 1
    //
    //                    documentscrollview.addGestureRecognizer(tap)
    //                }
    //                grobalsemaphore.wait()
    //            })
    //
    //
    //        }
    //
    //    }
    
    func cellheight(indexPath:IndexPath) -> CGFloat{
        
        if(cellheight.keys.contains(self.documents[indexPath.row].documentID) == true){
            return cellheight[self.documents[indexPath.row].documentID]!
        }else{
            
            let posttext = UILabel()
            posttext.text = documents[indexPath.row].get("posttext") as? String
            posttext.numberOfLines = 0
            let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
            
            
            cellheight[self.documents[indexPath.row].documentID] = screenWidth*0.24 + rect2.height + 20
            
            
            return screenWidth*0.24 + rect2.height + 20
            
            
        }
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
        commentbutton.setTitle(String(self.documents[indexPath.row].get("comment") as? Int ?? 0) , for: .normal)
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
        heartbutton.tag = 100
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
        heartbutton.setTitleColor(.darkGray, for: .normal)
        heartbutton.addTarget(self, action: #selector(heartButtonTapped(_:)), for: .touchUpInside)
        container.addSubview(heartbutton)
        cell.contentView.addSubview(container)
        self.cointexts[self.documents[indexPath.row].documentID] = container
    }
    
    
    func setuptextelse(cell:UITableViewCell,indexPath:IndexPath){
        var superchat = false
        if let superchat0 = self.documents[indexPath.row]["superchat"] as? Bool{
            superchat = superchat0
        }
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
        //        profilebutton2.addTarget(self,action: #selector(goprofile),
        //                                 for: UIControl.Event.touchUpInside)
        cell.contentView.addSubview(profilebutton2)
        
        profilename2.frame = self.profilenameframe
        profilename2.textColor = self.profilenametextColor
        if superchat {
            profilename2.textColor = .white
            if let superchatcoin = self.documents[indexPath.row]["superchatcoin"] as? Int{
                let superchatnum = UIButton()
                superchatnum.setTitle(String(superchatcoin), for: .normal)
                    if let image = UIImage(systemName: "c.circle") {
                        let whiteImage = image.withTintColor(.white, renderingMode: .alwaysOriginal)
                        superchatnum.setImage(whiteImage, for: .normal)
                        superchatnum.imageView?.contentMode = .scaleAspectFit
                        superchatnum.contentHorizontalAlignment = .right
                        let inset: CGFloat = 2
                        superchatnum.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
                        superchatnum.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
                        superchatnum.frame = CGRect(x: screenWidth/4, y: screenWidth/20 + 20, width: screenWidth*14/15 - screenWidth/4 + 10, height: 20)
                        cell.contentView.addSubview(superchatnum)
                    }
            }
        }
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
        if superchat {
            reportimage.tintColor = .white
        }
        
        let uid = self.documents[indexPath.row].get("uid") as! String
        if(preUID == Auth.auth().currentUser!.uid || uid == Auth.auth().currentUser!.uid ){
            reportbutton.addTarget(self,action: #selector(deletepost),
                                   for: UIControl.Event.touchUpInside)
        }else{
            reportbutton.addTarget(self,action: #selector(report),
                                   for: UIControl.Event.touchUpInside)
        }
        cell.contentView.addSubview(reportbutton)
        
        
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
            if superchat {
                posttext.textColor = .white
                posttext.frame = CGRect(x: screenWidth/4, y: screenWidth/20 + imagesize2/2 - 10 + screenWidth/15, width: rect2.width, height: rect2.height)
            }
            cell.contentView.addSubview(posttext)
            
            self.posttexts[self.documents[indexPath.row].documentID] = posttext
            
        }else{
            if let posttext = posttexts[self.documents[indexPath.row].documentID]{
                cell.contentView.addSubview(posttext)
            }
            
            
        }
        
    }
    
    
    func updateBackgroundColor(value: Int,cellview : UIView) {
        switch value {
        case 0...499:
            cellview.backgroundColor = UIColor.systemBlue
        case 500...999:
            cellview.backgroundColor = UIColor.systemGreen
        case 1000...1999:
            cellview.backgroundColor = UIColor.systemYellow
        case 2000...4999:
            cellview.backgroundColor = UIColor.systemOrange
        case 5000...9999:
            cellview.backgroundColor = UIColor.systemPink
        case 10000...50000:
            cellview.backgroundColor = UIColor.systemRed
        default:
            cellview.backgroundColor = UIColor.systemBlue
        }
    }



// セクションの個数を返す
func numberOfSections(in tableView: UITableView) -> Int {
    return 1
}

// セクションごとにセルの個数を返す
func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    return documents.count
    
    //        return self.documents!.documents.count ?? 0
}

// セルの中身を返す
func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    
    
    let cell = tableView.dequeueReusableCell(withIdentifier: "Default", for: indexPath)
    cell.contentView.backgroundColor = mainColor
    for subview in cell.contentView.subviews{
        subview.removeFromSuperview()
    }
    //
    if let superchatcoin = self.documents[indexPath.row]["superchatcoin"] as? Int{
        updateBackgroundColor(value: superchatcoin ,cellview : cell.contentView)
    }
    
    setuptextelse(cell: cell, indexPath: indexPath)
    //ホーム画像、名前、テキスト
    
    
    cell.textLabel?.textColor = self.subcolor
    cell.backgroundColor = mainColor
    
    if(cointexts.keys.contains(self.documents[indexPath.row].documentID) == true){
        cell.contentView.addSubview(cointexts[self.documents[indexPath.row].documentID]!)
    }else{
        setcommentlike(indexPath: indexPath,cell: cell,hasscroll: false)
    }
    
    
    //        if(documents[indexPath.row].data().keys.contains("imageurl0")||documents[indexPath.row].data().keys.contains("movieurl")){
    //            if(self.cellheight0.count <= indexPath.row + 1){
    //                let documentscrollview = UIScrollView()
    //                let postpagecontrol = UIPageControl()
    //                documentscrollview.tag = indexPath.row
    //                setupdocumentscroll(postpagecontrol:postpagecontrol,documentscrollview:documentscrollview,indexPath: indexPath, cell: cell)
    //                if(checkpost == 0){
    //                    self.scrollviews[indexPath.row] = documentscrollview
    //                    self.postpagecontrols[indexPath.row] = postpagecontrol
    //                    self.scrollviewnum[indexPath.row] = documentscrollview.tag
    //                }else if(checkpost == 1){
    //                    self.scrollviews2[indexPath.row] = documentscrollview
    //                    self.postpagecontrols2[indexPath.row] = postpagecontrol
    //                    self.scrollviewnum2[indexPath.row] = documentscrollview.tag
    //                }
    //
    //
    //                if(documents[indexPath.row].data().keys.contains("imageurl0")){
    //                    setimage(indexPath: indexPath, documentscrollview: documentscrollview)
    //                }
    //                if(documents[indexPath.row].data().keys.contains("movieurl")){
    //                    setupmovie(indexPath:indexPath,documentscrollview:documentscrollview)
    //                }
    //
    //
    //            }else{
    //                if(checkpost == 0){
    //                    cell.contentView.addSubview(self.scrollviews[indexPath.row]!)
    //                    cell.contentView.addSubview(self.postpagecontrols[indexPath.row]!)
    //                }else if(checkpost == 1){
    //                    cell.contentView.addSubview(self.scrollviews2[indexPath.row]!)
    //                    cell.contentView.addSubview(self.postpagecontrols2[indexPath.row]!)
    //                }
    //            }
    //        }
    //
    
    return cell
}

// セルの高さを返す
func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
    var height:CGFloat = 0.0;
    height = cellheight(indexPath:indexPath)
    
    
    
    return height
    
}

}




extension profilechat: UITableViewDelegate {
    
    // セルがタップされたときの処理を書く
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        self.view.endEditing(true)
        guard let cell = tableView.cellForRow(at: indexPath) else {
            return
        }
        // 遷移元のUIViewControllerからnavigationを使用して画面遷移する
        if let navigationController = profileviewcontroller.navigationController {
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let viewController = storyBoard.instantiateViewController(withIdentifier: "replyviewcontroller") as! replyviewcontroller
            if let containerView = self.cointexts[self.documents[indexPath.row].documentID] {
                for subview in containerView.subviews {
                    if let button = subview as? UIButton, button.tag == 100 {
                        viewController.topheart = button
                    }
                }
            }
            viewController.topdocument = self.documents[indexPath.row]
            navigationController.pushViewController(viewController, animated: true)
        }
        return
    }
    
    //    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
    //        scrollBeginingPoint = profilechat.maintableview.contentOffset.y
    //    }
    //
    //    // スクロールしたときの処理を書く
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        self.view.bringSubviewToFront(keyboardview)
        //        a3posttext.resignFirstResponder()
        profileviewcontroller.mainView.frame.origin.y = -maintableview.contentOffset.y
        profileviewcontroller.sectionView.frame.origin.y = max(-(maintableview.contentOffset.y) + profileviewcontroller.beginsectionviewpoint,0)
        //        profileviewcontroller.sectionView2.frame.origin.y = max(-(self.maintableview.contentOffset.y) + profileviewcontroller.beginsectionviewpoint2,0)
        profileviewcontroller.view.bringSubviewToFront(profileviewcontroller.sectionView)
        if(!fromkeyboardshow){
            self.view.endEditing(true)
        }
        if isFetchingMoreData {
            return
        }
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let screenHeight = scrollView.frame.size.height

        if offsetY > contentHeight - screenHeight {
            isFetchingMoreData = true
            moredata()
        }
        return
    }
    
    
    
    //    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
    //        // 適当な高さ
    //        return tabbarheight
    //    }
    
}

//extension profilechat: UIScrollViewDelegate {
//
//    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
//        if(scrollView.tag != -1){
//            if(checkpost == 0){
//                self.postpagecontrols[scrollView.tag]!.currentPage = Int(Int(scrollView.contentOffset.x) / Int(scrollView.frame.width))
//            }else if(checkpost == 1){
//                self.postpagecontrols2[scrollView.tag]!.currentPage = Int(Int(scrollView.contentOffset.x) / Int(scrollView.frame.width))
//            }
//        }
//    }
//}

extension profilechat: UITextFieldDelegate {
    

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        
        if let newValue = Int(newText) {
            if newValue > 50000 {
                textField.text = "50000"
                return false
            }
            if newValue < 0 {
                textField.text = nil
                return false
            }
            if newValue == 0{
                return false
            }
            updateBackgroundColor(for:newValue)
            return true
        } else {
            if(newText == ""){
                return true
            }else{
                return false
            }
        }
    }
    
    func updateBackgroundColor(for value: Int) {
        switch value {
        case 0...499:
            superchatview.backgroundColor = UIColor.systemBlue
        case 500...999:
            superchatview.backgroundColor = UIColor.systemGreen
        case 1000...1999:
            superchatview.backgroundColor = UIColor.systemYellow
        case 2000...4999:
            superchatview.backgroundColor = UIColor.systemOrange
        case 5000...9999:
            superchatview.backgroundColor = UIColor.systemPink
        case 10000...50000:
            superchatview.backgroundColor = UIColor.systemRed
        default:
            superchatview.backgroundColor = UIColor.systemBlue
        }
    }


    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}


extension profilechat: UITextViewDelegate {
    
    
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
        self.fitssize = self.a3posttext.sizeThatFits(CGSize(width: screenWidth*11/15, height: 30))
        
        if(self.fitssize.height < screenWidth/3){
            
            self.a3posttext.frame = CGRect(x:60, y:10, width: screenWidth*11/15 - 10, height: fitssize.height)
            self.keyboardview.frame.origin.y = self.gapHeight - self.fitssize.height + screenHeight*0.05
            self.superchatview.frame.origin.y = self.keyboardview.frame.origin.y - 50
            
        }else{
            self.a3posttext.frame = CGRect(x:60, y:10, width: screenWidth*11/15 - 10, height: screenWidth/3)
            self.keyboardview.frame.origin.y = self.gapHeight - screenWidth/3 + screenHeight*0.05
            self.superchatview.frame.origin.y = self.keyboardview.frame.origin.y - 50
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



class CustomTextView: UITextView {
    let placeholderLabel: UILabel = UILabel()

    var placeholder: String? {
        didSet {
            placeholderLabel.text = placeholder
            placeholderLabel.sizeToFit()
        }
    }

    override var text: String! {
        didSet {
            textDidChange()
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        setupPlaceholder()
    }

    private func setupPlaceholder() {
        addSubview(placeholderLabel)
        placeholderLabel.textColor = .lightGray
        placeholderLabel.isHidden = !text.isEmpty

        // Adjust placeholder position here
        placeholderLabel.frame.origin = CGPoint(x: 10, y: 10)
        placeholderLabel.font = self.font
    }

    private func textDidChange() {
        placeholderLabel.isHidden = !text.isEmpty
    }
}
