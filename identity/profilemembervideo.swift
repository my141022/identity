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
import Kronos


private var myTabBa2:UITabBar!
private var myTabBar2:UITabBar!


class profilemembervideo: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate,UITabBarDelegate, UIGestureRecognizerDelegate, UIViewControllerTransitioningDelegate{
    
    
    
    let imagePicker = UIImagePickerController()
    var profilebutton = UIButton()
    let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
    let followtext = UIButton()
    let comnitytext = UIButton()
    let comnitiertext = UIButton()
    let profilename = UILabel()
    let edit = UIButton()
    let member = UIButton()
    let follow = UIButton()
    let maintableview = UITableView()
    let mainView = UIView()
    let whatiam = UILabel()
    let posts: QuerySnapshot? = nil
    var cellheight : [String : CGFloat] = [:]
    var scrollviewnum: [Int: Int] = [:]
    var scrollviewnum2: [Int: Int] = [:]
    var videonum: [Int: Int] = [:]
    var profilebuttons : [String : UIButton] = [:]
    var imageviews : [String : UIImageView] = [:]
    var profilebuttons0 : [String : UIButton] = [:]
    var profilenames : [String : UILabel] = [:]
    var posttexts  : [String : UILabel] = [:]
    var cointexts  : [String : UIView] = [:]
    var rect = CGSize(width: 0, height: 0)
    var rect5 = CGSize(width: 0, height: 0)
    var rect7 = CGSize(width: 0, height: 0)
    var Posts: QuerySnapshot!
    var Postsx: QuerySnapshot!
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
    
    var asset : [String:AVURLAsset] = [:]
    //    var asset2 : [AVURLAsset] = []
    var cgImages : [CGImage] = []
    //    var cgImages : [CGImage] = []
    var playerItem : AVPlayerItem!
    var videoPlayer = AVPlayer()
    let capturingTime: CMTime = CMTimeMakeWithSeconds(Float64(0), preferredTimescale: 1)
    var tagcount: Int = 0
    var videocount: Int = 0
    let grobalsemaphore = DispatchSemaphore(value: 0)
    let grobalsemaphore2 = DispatchSemaphore(value: 0)
    var maxWordCount: Int = 150 //最大文字数
    var wordCountLabel = UILabel()
    var textviewheight = screenWidth*0.05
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
    var scrollBeginingPoint: CGFloat!
    var documents = Array<QueryDocumentSnapshot>()
    var purchaselist: [String] = []
    var idtocell : [String:UITableViewCell] = [:]
    var idtoint  : [String:Int] = [:]
    var idnumber = 0
    var n = 0
    var profileviewcontroller : profileViewController!
    var lastDocumentSnapshot: DocumentSnapshot? = nil
    let batchSize: Int = 10
    var Allquery: Query!
    var isFetchingMoreData = false
    var isAllDataFetched = false
    
    init(parentview:profileViewController){
        super.init(nibName: nil, bundle: nil)
        self.profileviewcontroller = parentview
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        postdatafromfirebase()
        fetchDataFromFirebase()
        checkmember()
        self.view.addSubview(self.maintableview)
        self.view.backgroundColor = .clear

    }
    
    
    func postdatafromfirebase(){
        var blocklist : [String] = []
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("block").document("block").getDocument(){ [self] (document , error) in
            if error != nil {
                return
            }else{
                if let document = document,document.exists {
                    if let block = document.data(){
                        blocklist = block.filter { $0.value as! Bool }.map { $0.key }
                    }
                }
                if(blocklist.contains(preUID) == false){
                    self.Allquery = Firestore.firestore().collection("users").document(preUID).collection("commovie").order(by :"date",descending: true)
                    self.Allquery.limit(to: self.batchSize).getDocuments(){ [self] (posts , error) in
                        
                        if error != nil {
                            
                            return
                        }else{
                            guard let posts = posts else{return}
                            self.documents.append(contentsOf: posts.documents)
                            if let lastDocument = posts.documents.last {
                                self.lastDocumentSnapshot = lastDocument
                            }
                            n += 1
                            if(n == 3){
                                setupmaintableview()
                            }
                        }
                    }
                }
            }
        }

    }
    
    func checkmember(){
        if(preUID == Auth.auth().currentUser?.uid || subscriptionuid.keys.contains(preUID)){
            ismember = true
            n += 1
            if(n == 3){
                setupmaintableview()
            }
        }else{
            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(preUID).getDocument { [self] (document, error) in
                if error != nil {
                    return
                }
                if let document = document, document.exists {
                    let timestamp = document["date"] as! Timestamp
                    let date = timestamp.dateValue()
                    Clock.sync(completion:  { [self] now, offset in
                        if(date > now!){
                            ismember = true
                            n += 1
                            if(n == 3){
                                setupmaintableview()
                            }
                        }else{
                            ismember = false
                            n += 1
                            if(n == 3){
                                setupmaintableview()
                            }
                            
                        }
                    })
                } else {
                    ismember = false
                    n += 1
                    if(n == 3){
                        setupmaintableview()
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
                Allquery.start(afterDocument: self.lastDocumentSnapshot!).limit(to: self.batchSize).getDocuments() { [self] (posts, error) in
                    if let error = error {
                        print("Error fetching home posts: \(error.localizedDescription)")
                        return
                    }
                    guard let posts = posts else { return }
                    
                    if posts.documents.isEmpty {
                        self.isAllDataFetched = true
                        return
                    }
                    
                    if let lastDocument = posts.documents.last {
                        self.documents.append(contentsOf: posts.documents)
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
    
    func fetchDataFromFirebase() {
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("purchase").whereField("type", isEqualTo: "video").getDocuments() { [self] (purchaseSnapshot, error) in
            if let error = error {
                n += 1
                if(n == 3){
                    setupmaintableview()
                }
                print("Error fetching blocklist: \(error.localizedDescription)")
                return
            }
            guard let purchaseSnapshot = purchaseSnapshot else { return }
            for document in purchaseSnapshot.documents {
                purchaselist.append(document.documentID)
            }
            n += 1
            if(n == 3){
                setupmaintableview()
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
        maintableview.contentInset = UIEdgeInsets(top: 0,left: 0, bottom: screenWidth/3,right: 0)
        self.mainView.frame = CGRect(x: 0, y: 0, width: profileviewcontroller.mainView.frame.width, height: profileviewcontroller.mainView.frame.height)
        maintableview.tableHeaderView = self.mainView
        self.mainView.isHidden = true
        self.mainView.isUserInteractionEnabled = false
        view.addSubview(maintableview)
        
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
    
    @objc func purchasevideo(_ sender: UITapGestureRecognizer){
        if let imageView = sender.view as? UIImageView {
            let image = imageView.image
            let indexPath = IndexPath(row: imageView.tag, section: 0)
            let postText = (self.documents[indexPath.row].get("posttext") as? String) ?? ""
            let uid = (self.documents[indexPath.row].get("uid") as? String) ?? ""
            let coin = (self.documents[indexPath.row].get("coin") as? Int) ?? 0
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let viewController = storyBoard.instantiateViewController(withIdentifier: "PurchaseVideo") as! PurchaseVideo
            viewController.from = "member"
            viewController.parentviewcontroller = self
            viewController.index = indexPath
            viewController.release = self.documents[indexPath.row].get("release") as? String ?? ""
            viewController.thumbnailurl = self.documents[indexPath.row].get("thumbnail") as! String
            viewController.modalPresentationStyle = .fullScreen
            viewController.purchasedocumentid = self.documents[indexPath.row].documentID
            viewController.thumbnailimage = image ?? UIImage()
            viewController.postdocument = self.documents[indexPath.row]
            viewController.pricenum = CGFloat(coin)
            viewController.posttext = postText
            viewController.uid = uid
//            viewController.presentationController?.delegate = self
            present(viewController, animated: true, completion: nil)
        }
    }
    
    @objc func govideo(_ sender: UITapGestureRecognizer){
        if let navigationController = profileviewcontroller.navigationController {
            let backButtonImage = UIImage(systemName:"multiply")
            navigationController.navigationItem.leftBarButtonItem = UIBarButtonItem.init(image: backButtonImage, style: .plain, target: self, action: #selector(backhome))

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
            navigationController.pushViewController(playerView, animated: false)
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
        let documentRef = db.collection("users").document(uid).collection("commovie").document(self.documents[indexPath.row].documentID)
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            do{
                let document: DocumentSnapshot = try transaction.getDocument(documentRef)
                guard var newlikes = document.get("likes") as? Int else{
                    return
                }
                if(selected){
                    newlikes = newlikes + 1
                }else{
                    newlikes = newlikes - 1
                }
                transaction.updateData(["likes": newlikes], forDocument: documentRef)
                var likedBy = document.get("likedBy") as? [String: Bool] ?? [:]
                likedBy[Auth.auth().currentUser!.uid] = selected
                transaction.updateData(["likedBy": likedBy], forDocument: documentRef)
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
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        let notification = NotificationCenter.default
        
    }
    
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    @objc func memberonly(){
        let alert = UIAlertController(title: "情報", message: "会員のみが利用可能です", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    func memberonly2(){
        let alert = UIAlertController(title: "情報", message: "会員のみが利用可能です", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }


    
    @objc func report(_ sender : UIButton){
        let alert = UIAlertController(title: "報告", message: "", preferredStyle: .actionSheet)//←ここを変更
        let report = UIAlertAction(title: "この投稿を報告する", style: .destructive) { [self] (action) in
            
            Firestore.firestore().collection("report").document().setData(
                [   "reporteduid" :self.documents[sender.tag].get("uid") as! String,
                    "wayuid":self.documents[sender.tag].get("uid") as! String,
                    "waycollection" : "posts",
                    "documentid" : self.documents[sender.tag].documentID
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
            let alert: UIAlertController = UIAlertController(title: "アラート表示", message: "この投稿を削除してもよろしいですか？", preferredStyle:  UIAlertController.Style.alert)

            let defaultAction: UIAlertAction = UIAlertAction(title: "削除", style: UIAlertAction.Style.destructive, handler:{
                (action: UIAlertAction!) -> Void in
                let fileURLsToDelete = self.documents[sender.tag].data().values
                let stringValues = fileURLsToDelete.compactMap { $0 as? String }
                let documentID = self.documents[sender.tag].documentID
                let db = Firestore.firestore()
//                let db2 = Firestore.firestore().collection("home").document(documentID)
                let db3 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("commovie").document(documentID)
                let db4 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("commovie").document(documentID).collection("reply")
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
                
                        db.runTransaction({ [self] (transaction, errorPointer) -> Any? in
                            do{
//                                let document: DocumentSnapshot = try transaction.getDocument(db2)
//                                if(document.exists){
//                                    transaction.deleteDocument(db2)
//                                }
                                let document2: DocumentSnapshot = try transaction.getDocument(db3)
                                if(document2.exists){
                                    if let data = document2.data(){
                                        if(data["bought"] as? Int == 0){
                                            deleteAllFilesFromStorage(urls: stringValues) {
                                            }
                                        }
                                    }
                                }
                                transaction.deleteDocument(db3)
                            } catch let error as NSError {
                                errorPointer?.pointee = error
                                return nil
                            }
                            return nil
                        }) { (object, error) in
                            if let error = error {
                                print("トランザクション中にエラーが発生しました: \(error)")
                            } else {
                                print("トランザクションが正常に完了しました")
                                // 削除が完了した場合の処理をここに記述する
                                subpostnum()
                                let alert = UIAlertController(title: "情報", message: "削除が完了しました", preferredStyle: .alert)
                                let okAction = UIAlertAction(title: "OK", style: .default) { (_) in
                                    self.documents.remove(at: sender.tag)
                                    maintableview.reloadData()
                                }
                                alert.addAction(okAction)
                                present(alert, animated: true, completion: nil)
                            }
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
    
    
    func subpostnum() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("User not logged in")
            return
        }

        let userDocRef = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid)

        userDocRef.getDocument { (document: DocumentSnapshot?, error: Error?) in
            if let error = error {
                print("Error getting document: \(error)")
                return
            }

            guard let document = document, document.exists else {
                return
            }

            // ドキュメントが存在する場合
            var updateData: [String: Any] = [:]

            if let membervideopostnum = document.data()?["membervideopostnum"] as? Int {
                updateData["membervideopostnum"] = membervideopostnum - 1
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
    
    
    func deleteAllFilesFromStorage(urls: [String], currentIndex: Int = 0, completion: @escaping () -> Void) {
        guard currentIndex < urls.count else {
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
extension profilemembervideo: UITableViewDataSource {
    
    
    func cellheight(indexPath:IndexPath) -> CGFloat{
        
        if(cellheight.keys.contains(self.documents[indexPath.row].documentID) == false){
            let posttext = UILabel()
            posttext.text = self.documents[indexPath.row].get("posttext") as? String
            posttext.numberOfLines = 0
            let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
            cellheight[self.documents[indexPath.row].documentID] = screenWidth*13/15*9/16 + rect2.height + screenWidth*0.2 + 20
            return screenWidth*13/15*9/16 + rect2.height  + screenWidth*0.2
        }else{
            return cellheight[self.documents[indexPath.row].documentID] ?? 0
        }
    }
    
    
    
    func setuptextelse(cell:UITableViewCell,indexPath:IndexPath){
        
        let reportbutton = UIButton()
        reportbutton.frame = CGRect(x: screenWidth*14/15 - 20, y: screenWidth/20  - 10, width: 30, height: 30)
        let reportimage = UIImageView(image: UIImage(systemName: "ellipsis"))
        reportimage.frame = CGRect(x: 0, y: 0, width: 25, height: 7)
        reportimage.center = CGPoint(x: 15, y: 15)
        reportimage.tintColor = .gray
        reportbutton.addSubview(reportimage)
        reportbutton.tag = indexPath.row
        //        reportbutton.backgroundColor = .red
        if(preUID == Auth.auth().currentUser!.uid){
            reportbutton.addTarget(self,action: #selector(deletepost),
                                   for: UIControl.Event.touchUpInside)
        }else{
            reportbutton.addTarget(self,action: #selector(report),
                                   for: UIControl.Event.touchUpInside)
        }
        cell.contentView.addSubview(reportbutton)
        
        if(posttexts.keys.contains(self.documents[indexPath.row].documentID) == true && imageviews.keys.contains(self.documents[indexPath.row].documentID) == true){
            if let posttext = posttexts[self.documents[indexPath.row].documentID],let imageview = self.imageviews[self.documents[indexPath.row].documentID],let cointext = self.cointexts[self.documents[indexPath.row].documentID]{
                cell.contentView.addSubview(imageview)
                cell.contentView.addSubview(posttext)
                cell.contentView.addSubview(cointext)
                return
            }
        }
        
        
        let posttext = UILabel()
        posttext.text = (self.documents[indexPath.row].get("posttext") as? String)!
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        posttext.frame = CGRect(x: screenWidth/15, y:screenWidth/15, width: rect2.width, height: rect2.height)
        posttext.numberOfLines = 0
        posttext.textColor = posttexttextColor
        
        let imageView = UIImageView(frame: CGRect(x:screenWidth/15, y: rect2.height + screenWidth/15 + 20, width: screenWidth*13/15, height: screenWidth*13/15*9/16))
        
        let container = UIView()
        container.frame = CGRect(x: 0, y:rect2.height + screenWidth/15 + 30 + screenWidth*13/15*9/16, width: screenWidth, height: screenWidth/10)
        let button = UIButton(type: .system)
        if(String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) == "0"){
            button.setTitle("FREE", for: .normal)
        }else{
            button.setTitle(String((self.documents[indexPath.row].get("coin") as? Int) ?? 0), for: .normal)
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
        if(self.purchaselist.contains(self.documents[indexPath.row].documentID) || (preUID == Auth.auth().currentUser?.uid && String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) != "0")){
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
//        cointext.frame = CGRect(x: screenWidth/15, y:rect2.height + screenWidth/15 + 30 + screenWidth*13/15*9/16, width: screenWidth*13/15, height: screenWidth/10)
//        cointext.textAlignment = .right
//        cointext.numberOfLines = 0
//        cointext.textColor = posttexttextColor
//        cell.contentView.addSubview(cointext)
//        self.cointexts[self.documents[indexPath.row].documentID] = cointext
        
        imageView.contentMode = .scaleAspectFit
        imageView.tag = indexPath.row
        imageView.layer.cornerRadius = screenWidth*0.05
        imageView.clipsToBounds = true
        var tap = UITapGestureRecognizer(target: self, action: #selector(self.purchasevideo(_:)))
        if(String((self.documents[indexPath.row].get("coin") as? Int) ?? 0) == "0" || ispurchased == true){
            tap = UITapGestureRecognizer(target: self, action: #selector(self.govideo(_:)))
        }
        if(ismember == false){
            tap = UITapGestureRecognizer(target: self, action: #selector(memberonly))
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
        let durationlabel = UILabel()
        do{
            DispatchQueue.global().async{ [self] in
                if(self.asset.keys.contains(self.documents[indexPath.row].documentID) == false){
                    if let url = self.documents[indexPath.row].get("movieurl") as? String,let url2 = URL(string: url){
                        self.asset[self.documents[indexPath.row].documentID] = AVURLAsset(url: url2)
                    }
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
        cell.contentView.addSubview(posttext)
        self.posttexts[self.documents[indexPath.row].documentID] = posttext

        
        let commentbutton = UIButton(type: .system)
        commentbutton.setTitle(String(self.documents[indexPath.row].get("comment") as? Int ?? 0) , for: .normal)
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
        
        
        
        setuptextelse(cell: cell, indexPath: indexPath)
        
        
        cell.textLabel?.textColor = self.subcolor
        cell.backgroundColor = .clear
        
        cell.contentView.backgroundColor = mainColor
        
        return cell
    }
    
    // セルの高さを返す
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        var height:CGFloat = 0.0;
        height = cellheight(indexPath:indexPath)
        
        
        
        return height
        
    }
    
}




extension profilemembervideo: UITableViewDelegate {
    
    // セルがタップされたときの処理を書く
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        self.view.endEditing(true)
        if(ismember){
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
                            viewController.topheart = button
                        }
                    }
                }
                viewController.topdocument = self.documents[indexPath.row]
                navigationController.pushViewController(viewController, animated: true)
            }
            return
        }else{
            memberonly2()
        }
    }
    
//
//    // スクロールしたときの処理を書く
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        self.view.bringSubviewToFront(keyboardview)

        profileviewcontroller.mainView.frame.origin.y = -self.maintableview.contentOffset.y
        profileviewcontroller.sectionView.frame.origin.y = max(-(self.maintableview.contentOffset.y) + profileviewcontroller.beginsectionviewpoint,0)
        profileviewcontroller.view.bringSubviewToFront(profileviewcontroller.sectionView)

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


    
}





