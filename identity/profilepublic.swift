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



private var myTabBa2:UITabBar!
private var myTabBar2:UITabBar!

let tabbarheight = 45.0
var grobalpagecontrol = UIPageControl()


let imagesize = screenWidth/6
let imagesize2 = screenWidth/8
var preuidname = ""
var preuidimagepath = ""
var preuidwhatiam = ""
var preuidimage = UIImage()

class profilepublic: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate,UITabBarDelegate, UIGestureRecognizerDelegate, UIViewControllerTransitioningDelegate{
    
    
    
    let imagePicker = UIImagePickerController()
    var profilebutton = UIButton()
    let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
    let followtext = UIButton()
    let followertext = UIButton()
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
    var cointexts  : [String : UIView] = [:]
    var postpagecontrols : [Int : UIPageControl] = [:]
    var scrollviews : [String : UIScrollView] = [:]
    var cellheight : [String : CGFloat] = [:]
    var rect = CGSize(width: 0, height: 0)
    var rect5 = CGSize(width: 0, height: 0)
    var rect7 = CGSize(width: 0, height: 0)
    var Posts: QuerySnapshot!
    var Postsx: QuerySnapshot!
    var checkpost = 0;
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
    let hideview = UIView()
    let hideviewtext = UILabel()
    var ismember = false
    var scrollBeginingPoint: CGFloat!
    var documents = Array<QueryDocumentSnapshot>()
    var idtocell : [String:UIView] = [:]
    var idtoint  : [String:Int] = [:]
    var idnumber = 0
    var profileviewcontroller : profileViewController!
    var lastDocumentSnapshot: DocumentSnapshot? = nil
    let batchSize: Int = 3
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

        
        
        
        getfromfirebase()
        postdatafromfirebase()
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
                    self.Allquery = Firestore.firestore().collection("users").document(preUID).collection("posts").order(by :"date",descending: true)
                    self.Allquery.limit(to: self.batchSize).getDocuments(){ [self] (posts , error) in
                        
                        if error != nil {
                            
                            return
                        }else{
                            guard let posts = posts else{return}
                            self.documents.append(contentsOf: posts.documents)
                            if let lastDocument = posts.documents.last {
                                self.lastDocumentSnapshot = lastDocument
                            }
                            setupmaintableview()
                            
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

    
    func getfromfirebase(){
        Firestore.firestore().collection("users").document(preUID).getDocument(){ [self] (data , error) in
//            print(data?.data())
//            print(preUID)
            if error != nil {
                
                return
            }else{
                if let document = data, !document.exists {
                    storyboardclass.alert()
//                    self.dismiss(animated: true)
                    return
                }
                preuidname = data?.get("name") as! String
                let imageurl = data?.get("imageurl") as! String
                preuidimagepath = data?.get("profileimagepath") as! String
                preuidwhatiam = data?.get("whatiam") as! String
//                profilename.text = preuidname
                if imageurl != ""{
                    if let url = URL(string: imageurl) {
                        URLSession.shared.dataTask(with: url) { (data, response, error) in
                            // Error handling...
                            guard let imageData = data else { return }
                            DispatchQueue.main.async { [self] in
                                if let image = UIImage(data: imageData){
                                    preuidimage = image
                                    maintableview.reloadData()
                                }
                            }
                        }.resume()
                    }
                }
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
        let height = profileviewcontroller.mainView.frame.height
        self.mainView.frame = CGRect(x: 0, y: 0, width: profileviewcontroller.mainView.frame.width, height: height + tabbarheight)
        maintableview.tableHeaderView = self.mainView
        self.mainView.isHidden = true
        self.mainView.isUserInteractionEnabled = false
        view.addSubview(maintableview)
        
    }

    
    @objc func close(_ sender : Any) {
        self.view.endEditing(true)
        
    }
    
    @objc func govideo(_ sender: UITapGestureRecognizer){
        if let navigationController = profileviewcontroller.navigationController {
            let backButtonImage = UIImage(systemName:"multiply")
                navigationController.navigationBar.backIndicatorImage = backButtonImage
                navigationController.navigationBar.backIndicatorTransitionMaskImage = backButtonImage
            self.playerItem = AVPlayerItem(asset: self.asset[self.documents[sender.view!.tag].documentID]!)
            self.videoPlayer = AVPlayer(playerItem: playerItem)
            let playerView = AVPlayerViewController()
            playerView.player = self.videoPlayer
//            navigationController.setNavigationBarHidden(true, animated: false)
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
        let documentRef = db.collection("home").document(self.documents[indexPath.row].documentID)
        let documentRef2 = db.collection("users").document(uid).collection("posts").document(self.documents[indexPath.row].documentID)
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            do{
                let document: DocumentSnapshot = try transaction.getDocument(documentRef)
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
                if(document.exists){
                    var newscore = 0
                    if let score = document.get("score") as? Int {
                        newscore = score
                    }
                    newscore = newscore + 1
                    transaction.updateData(["likes": newlikes,"score":newscore,"likedBy": likedBy], forDocument: documentRef)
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
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        let notification = NotificationCenter.default
        
    }
    
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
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

            let defaultAction: UIAlertAction = UIAlertAction(title: "削除", style: UIAlertAction.Style.destructive, handler:{ [self]
                (action: UIAlertAction!) -> Void in
                let fileURLsToDelete = self.documents[sender.tag].data().values
                let stringValues = fileURLsToDelete.compactMap { $0 as? String }
                let documentID = self.documents[sender.tag].documentID
                let db = Firestore.firestore()
                let db2 = Firestore.firestore().collection("home").document(documentID)
                let db3 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("posts").document(documentID)
                let db4 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("posts").document(documentID).collection("reply")
                    let batch = db.batch()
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
                
                    deleteAllFilesFromStorage(urls: stringValues) {


                    }
                db.runTransaction({ (transaction, errorPointer) -> Any? in
                    do{
                        let document: DocumentSnapshot = try transaction.getDocument(db2)
                        if(document.exists){
                            transaction.deleteDocument(db2)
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

        if let publicpostnum = document.data()?["publicpostnum"] as? Int {
            updateData["publicpostnum"] = publicpostnum - 1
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
        // すべてのファイルが削除された場合にcompletionを実行
        completion()
        return
    }
    let currentURL = urls[currentIndex]
    if(isValidURL(urlString: currentURL) == false){
        deleteAllFilesFromStorage(urls: urls, currentIndex: currentIndex + 1, completion: completion)
        return
    }
    let storage = Storage.storage()
    let storageRef = storage.reference(forURL: currentURL)
    // ファイルを削除
    storageRef.delete { error in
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


extension profilepublic: UITableViewDataSource {
    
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
    
    func countImageUrls(documentdata:[String: Any]) -> Int {
        var imageUrlCount = 0
            if let data = documentdata as? [String: Any] {
                for key in data.keys {
                    if key.hasPrefix("imageurl") {
                        imageUrlCount += 1
                    }
                }
            }
        return imageUrlCount
    }
    
    func setimage(indexPath:IndexPath,postscrollview:UIScrollView){
        
        for index in 0 ..< (countImageUrls(documentdata: self.documents[indexPath.row].data())){
            DispatchQueue.global().async{ [self] in
                    var data = Data()
                    do{
                 
                        data = try Data(contentsOf: URL(string: self.documents[indexPath.row].get("imageurl" + String(index)) as! String )!)
                        DispatchQueue.main.async{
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
            let assettmp = AVURLAsset(url: URL(string: self.self.documents[indexPath.row].get("movieurl") as! String )!)
            let imageGenerator = AVAssetImageGenerator(asset: assettmp)
            imageGenerator.requestedTimeToleranceAfter = CMTime.zero
            imageGenerator.requestedTimeToleranceBefore = CMTime.zero
            frameForTimes.append(NSValue(time: self.capturingTime))
            
            imageGenerator.appliesPreferredTrackTransform = true
            grobalsemaphore.signal()
            imageGenerator.generateCGImagesAsynchronously(forTimes: frameForTimes, completionHandler: { [self] requestedTime, image, actualTime, result, error in
                DispatchQueue.main.async {
                    let imageView = UIImageView(frame: CGRect(x:0, y: 0, width: screenWidth, height: screenWidth*4/3))
                    if let image = image{
                        imageView.image = UIImage(cgImage: image)
                    }
                    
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
        
        
        
        if(self.cellheight.keys.contains(self.documents[indexPath.row].documentID) == false){
            let posttext = UILabel()
            posttext.text = self.documents[indexPath.row].get("posttext") as? String
            posttext.numberOfLines = 0
            let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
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
    }
    
    
    
    func setuptextelse(cell:UITableViewCell,indexPath:IndexPath){
        
        
        let profilename2 = UILabel()
        profilename2.frame = profilenameframe
        profilename2.textColor = profilenametextColor
        
        profilename2.text = preuidname
        
        profilename2.font = UIFont.boldSystemFont(ofSize: 17)
        cell.contentView.addSubview(profilename2)
        
        let profilebutton2 = UIButton()
        let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
        personimage.frame = self.personimageframe
        personimage.center = self.personimagecenter
        profilebutton2.addSubview(personimage)
        
        if(preuidimagepath != ""){
            profilebutton2.setImage(preuidimage, for: .normal)
            profilebutton2.layer.cornerRadius = profilebuttonfloat
            profilebutton2.clipsToBounds = true
            personimage.removeFromSuperview()
        }
        
        
        let reportbutton = UIButton()
        reportbutton.frame = CGRect(x: screenWidth*14/15 - 20, y: screenWidth/20  - 10, width: 30, height: 30)
        let reportimage = UIImageView(image: UIImage(systemName: "ellipsis"))
        reportimage.frame = CGRect(x: 0, y: 0, width: 25, height: 7)
        reportimage.center = CGPoint(x: 15, y: 15)
        reportimage.tintColor = .gray
        reportbutton.addSubview(reportimage)
        reportbutton.tag = indexPath.row
        if(preUID == Auth.auth().currentUser!.uid){
            reportbutton.addTarget(self,action: #selector(deletepost),
                                   for: UIControl.Event.touchUpInside)
        }else{
            reportbutton.addTarget(self,action: #selector(report),
                                   for: UIControl.Event.touchUpInside)
        }
        cell.contentView.addSubview(reportbutton)
        
        
        
        
        
        
        profilebutton2.frame = self.profilebuttonframe
        profilebutton2.backgroundColor = profilebuttonbackgroundcolor
        profilebutton2.tintColor = profilebuttonbackgroundcolor
        profilebutton2.layer.borderColor = profilebuttontintcolor.cgColor
        profilebutton2.layer.cornerRadius = profilebuttonfloat
        cell.contentView.addSubview(profilebutton2)
        
        
        
        
        let posttext = UILabel()
        posttext.text = (self.documents[indexPath.row].get("posttext") as? String)!
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        posttext.frame = CGRect(x: screenWidth/4, y: screenWidth/20 + imagesize2/2 - 10 + screenWidth/15, width: rect2.width, height: rect2.height)
        posttext.numberOfLines = 0
//        posttext.backgroundColor = .white
        posttext.textColor = posttexttextColor
        cell.contentView.addSubview(posttext)
       
        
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
        
        cell.contentView.backgroundColor = mainColor
//        idtocell[self.documents[indexPath.row].documentID] = cell.contentView
        return cell
    }
    
    // セルの高さを返す
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        var height:CGFloat = 0.0;
        height = cellheight(indexPath:indexPath)
        
        
        
        return height
        
    }
    
}




extension profilepublic: UITableViewDelegate {
    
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

extension profilepublic: UIScrollViewDelegate {
    
   func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if(scrollView.tag != -1){
            
            self.postpagecontrols[scrollView.tag]!.currentPage = Int(Int(scrollView.contentOffset.x) / Int(scrollView.frame.width))
            
        }
    }
}



