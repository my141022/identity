//

import UIKit
import AVKit
import StoreKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import PKHUD
import Foundation
import Kronos


var commonwhatiam = ""
var commonprofileusername = ""
var commonprofileimage = UIImage()
var commonprofileimagepath = ""
var commonmembercoin : [Int] = []
//var preUID = ""
var storyboardclass = MainViewController()
let lastEULAversion = 1
var subscriptionuid : [String:Bool] = [:]


class MainViewController: UIViewController, UITabBarDelegate, UIGestureRecognizerDelegate, UIViewControllerTransitioningDelegate{
    
    
    var myTabBar = UITabBar()
    let secondview = UIView()
    let thirdview = UIView()
    let fourthview = UIView()
    let fifthview = UIView()
    let fixspace = UIView()
    
    
    
    typealias Transaction = StoreKit.Transaction
    let contentViewController = UINavigationController(rootViewController: UIViewController())
    let sidemenuViewController = SideViewController()
    let mainColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 1)
    private var isShownSidemenu: Bool {
        return sidemenuViewController.parent == self
    }
    
    let screenWidth = UIScreen.main.bounds.size.width
    let screenHeight = UIScreen.main.bounds.size.height
    let tabBarHeight:CGFloat = min(80,UIScreen.main.bounds.size.height/10)
    let maintableview = UITableView()
    var playerItem : AVPlayerItem!
    var videoPlayer = AVPlayer()
    var asset : [String : AVURLAsset] = [:]
    var posttexts : [String : UILabel] = [:]
    var Posts0: QuerySnapshot!
    var documents = Array<QueryDocumentSnapshot>()
    
    
    
    
    let imagePicker = UIImagePickerController()
    var profilebutton = UIButton()
    let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
    let profilename = UILabel()
    let edit = UIButton()
    let follow = UIButton()
    let mainView = UIView()
    let whatiam = UILabel()
    let posts: QuerySnapshot? = nil
    var postpagecontrols : [Int : UIPageControl] = [:]
    var rect = CGSize(width: 0, height: 0)
    var Posts: QuerySnapshot!
    var documentstmp = Array<QueryDocumentSnapshot>()
    var checkpost = 0;
    var scrollviews : [String : UIScrollView] = [:]
    var cellheight : [String : CGFloat] = [:]
    var imageviews : [String : UIImageView] = [:]
    var cointexts  : [String : UIView] = [:]
    var Userimage : [String : UIImage] = [:]
    var Username : [String : String] = [:]
    var coins : [String : Int] = [:]
    let subcolor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
    let personimageframe = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width/8 - 5, height: UIScreen.main.bounds.size.width/8 - 5)
    let personimagecenter = CGPoint(x:UIScreen.main.bounds.size.width/16, y:UIScreen.main.bounds.size.width/16)
    let profilebuttonfloat = CGFloat(UIScreen.main.bounds.size.width/16)
    let profilebuttonframe = CGRect(x: UIScreen.main.bounds.size.width/15, y: UIScreen.main.bounds.size.width/20, width: UIScreen.main.bounds.size.width/8, height: UIScreen.main.bounds.size.width/8)
    let profilebuttonbackgroundcolor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
    let profilebuttontintcolor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.7)
    let profilenametextColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
    let posttexttextColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
    let profilenameframe = CGRect(x: UIScreen.main.bounds.size.width/4, y: UIScreen.main.bounds.size.width/15, width: UIScreen.main.bounds.size.width/1.5, height: 20)
    let search = Setupsearch()
    var searchtext = UITextField()
    var qrcode = UIView()
    var qrimage = UIView()
    
    let capturingTime: CMTime = CMTimeMakeWithSeconds(Float64(0), preferredTimescale: 1)
    var videocount: Int = 0
    let grobalsemaphore = DispatchSemaphore(value: 0)
    let placeholder = "検索"
    let keyboardview = UIView()
    var isShown = false
    let secondviewtable = SetUpSecondView()
    let thirdviewcon = setupsummaryViewController()
    var searchtable = UITableView()
    let fixbutton = UIView()
    let nofollowtext = UILabel()
    let verifiedview = EmailVerifiedViewController()
    var lastDocumentSnapshot: DocumentSnapshot? = nil
    var firstDocumentSnapshot: DocumentSnapshot? = nil
    let batchSize: Int = 10
    var purchaselist: [String] = []
    var Allquery: Query!
    var Allquery2: Query!
    var n = 0
    var isFetchingMoreData = false
    var isAllDataFetched = false
    var blocklist: [String] = []
    
    override func viewDidLoad(){
        super.viewDidLoad()
        anonymousAuthentication()
        
    }
    
    override func viewWillAppear(_ animated: Bool){
        navigationController?.setNavigationBarHidden(true, animated: false)
        storyboardclass = self
        moredata2()

    }
    
    override func viewWillDisappear(_ animated: Bool) {
        secondviewtable.updateListenerTask?.cancel()
    }
    
    func allfunc(){
//        preUID = Auth.auth().currentUser?.uid ?? ""
        self.postdatafromfirebase()
        self.fetchDataFromFirebase()
        setupfixbutton()
        self.setuptabbar()
        getfromfirebase()
        self.myTabBar.delegate = self
        nofollowlabel()
        self.view.addSubview(verifiedview.view)
        observeUnfinishTransaction()
    }
    
    func anonymousAuthentication(){
        if(Auth.auth().currentUser == nil){
            Auth.auth().signInAnonymously() { [self] authResult, error in
                guard let user = authResult?.user else {
                    return
                }
                inituser()
            }
        }else{
            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).getDocument(){ (data , error) in
                if error != nil {
                    return
                }else{
                    if(data?.data() != nil){
                        self.allfunc()
                    }else{
                        Auth.auth().signInAnonymously() { [self] authResult, error in
                            guard let user = authResult?.user else {
                                return
                            }
                            inituser()
                        }
                    }
                }
            }
        }
    }
    
    func inituser(){
        var n = 0
        let docRef0 =         Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("EULA").document("EULA")
        let docRef =         Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("coin").document("coin")
        let docRef2 =         Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("profit").document("profit")
        let docRef3 =  Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid)
        
        docRef0.getDocument {(document, error) in
            if let document = document, !document.exists {
                
                Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("EULA").document("EULA").setData(
                    [
                        "version" : 0
                    ], completion: { [self] error in
                        if error != nil {
                            goviewcon()
                            return
                        } else {
                            n += 1
                            if(n==4){
                                allfunc()
                            }
                        }
                    })
            }
        }
        
        docRef.getDocument {(document, error) in
            if let document = document, !document.exists {
                
                Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("coin").document("coin").setData(
                    [
                        "coin" : 0
                    ], completion: { [self] error in
                        if error != nil {
                            goviewcon()
                            return
                        } else {
                            n += 1
                            if(n==4){
                                allfunc()
                            }
                        }
                    })
            }
        }
        
        docRef2.getDocument {(document, error) in
            if let document = document, !document.exists {
                
                Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("profit").document("profit").setData(
                    [
                        "profit" : 0
                    ], completion: { [self] error in
                        if error != nil {
                            goviewcon()
                            return
                        } else {
                            n += 1
                            if(n==4){
                                allfunc()
                            }
                        }
                    })
            }
        }
        
        docRef3.getDocument {(document, error) in
            if let document = document, !document.exists {
                Clock.sync(completion:  { now, offset in
                    Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).setData([
                        "name": "noname",
                        "profileimagepath" : "",
                        "imageurl" : "",
                        "whatiam" : "",
                        "match" : [],
                        "membercoin" : [500,1500,3000],
                        "date": now,
                    ], completion: { [self] error in
                        if error != nil {
                            goviewcon()
                            return
                        } else {
                            n += 1
                            if(n==4){
                                allfunc()
                            }
                        }
                    })
                })
            }
        }
    }
    
    func goviewcon() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "Secondview")
        viewController.modalPresentationStyle = .fullScreen
        present(viewController, animated: false, completion: nil)
        
    }
    
    func postdatafromfirebase() {
        self.documents = []
        let semaphore = DispatchSemaphore(value: 0)
        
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
                    Allquery = Firestore.firestore().collection("home").order(by: "date", descending: true)
                    Allquery2 = Firestore.firestore().collection("home").order(by: "date")
                    
                    Allquery.limit(to: self.batchSize).getDocuments() { [self] (posts, error) in
                        if let error = error {
                            print("Error fetching home posts: \(error.localizedDescription)")
                            return
                        }
                        guard let posts = posts else { return }
                        let filteredDocuments = posts.documents.filter { !blocklist.contains($0.data()["uid"] as? String ?? "") }
                        
                        if !posts.documents.isEmpty {
                            nofollowtext.isHidden = true
                        }
                        self.documents.append(contentsOf: filteredDocuments)
                        if let first = posts.documents.first{
                            self.firstDocumentSnapshot = first
                        }
                        if let lastDocument = posts.documents.last {
                            self.lastDocumentSnapshot = lastDocument
                        }
                        n += 1
                        if(n == 2){
                            setupmaintableview()
                        }
                    }
                } else {
                    Allquery = Firestore.firestore().collection("home").order(by: "date",descending: true).order(by: "score", descending: true)
                    Allquery2 = Firestore.firestore().collection("home").order(by: "date")
                    Allquery.limit(to: self.batchSize).getDocuments() { [self] (posts, error) in
                        if let error = error {
                            print("Error fetching home posts: \(error.localizedDescription)")
                            return
                        }
                        guard let posts = posts else { return }
                        
                        if !posts.documents.isEmpty {
                            nofollowtext.isHidden = true
                        }
                        self.documents.append(contentsOf: posts.documents)
                        if let first = posts.documents.first{
                            self.firstDocumentSnapshot = first
                        }
                        if let lastDocument = posts.documents.last {
                            self.lastDocumentSnapshot = lastDocument
                        }
                        
                        n += 1
                        if(n == 2){
                            setupmaintableview()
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
            if(n == 2){
                setupmaintableview()
            }
        }
    }
    
    
//    func observeTransactionUpdates() {
//        Task(priority: .background) {
//            for await verificationResult in Transaction.updates {
//                guard case .verified(let transaction) = verificationResult else {
//                    continue
//                }
//                await updateSubscriptionStatus()
//                if transaction.revocationDate != nil {
//                    print("lll")
//                    refundsubscription(product: transaction)
//                } else if let expirationDate = transaction.expirationDate {
//                    Clock.sync(completion:  { now, offset in
//                        if let currentClockDate = now,
//                           currentClockDate < expirationDate && !transaction.isUpgraded {
//                            print("b")
////                            print(transaction.productID)
//                            let string = transaction.productID
//                            let parts = string.split(separator: ".")
//                            guard let uidPart = parts.last else { return }
//                            let uidString = String(uidPart)
//                            subscriptionuid[uidString] = true
//                            print(subscriptionuid)
//                        }
//                    })
//                }
//
//                await transaction.finish()
//            }
//        }
//    }
    
    
    func observeUnfinishTransaction() {
        Task(priority: .background) {
            for await verificationResult in Transaction.unfinished {
                guard case .verified(let transaction) = verificationResult else {
                    continue
                }
                let transactionId = String(transaction.id)
                let string = transaction.productID
                let parts = string.split(separator: ".")
                guard let uidPart = parts.last else { return }
                let uidString = String(uidPart)
                let db = Firestore.firestore().collection("users").document(uidString).collection("transaction").document(transactionId)
                try db.setData(["uid":Auth.auth().currentUser!.uid]) { error in
                    if let error = error {
                        print("Error setting document: \(error.localizedDescription)")
                    } else {
                        Task{
                            do {
                                try await transaction.finish()
                            } catch {
                            }
                        }
                        print("Document successfully set!")
                    }
                }
            }
        }
    }
    
    
    
    
    func updatesubscription(product: Transaction) {
        Clock.sync(completion:  { [self] now, offset in
            if let newdate = now {
                updatesubscription2(now0: newdate,product:product)
        }else {
            return
       }
    })
    }
    
    func updatesubscription2(now0: Date, product: Transaction){
        let string = product.productID
        let price = NSDecimalNumber(decimal: product.price!).doubleValue
        let parts = string.split(separator: ".")
        guard let uidPart = parts.last else { return }
        let uidString = String(uidPart)
        let parts2 = string.components(separatedBy: ".")
        var secondFromRight = ""
        if parts2.count >= 2 {
            secondFromRight = parts2[parts2.count - 2]
        }
        var duration: CGFloat = 0
        switch secondFromRight {
        case "1":
            duration = 1
        case "2":
            duration = 3
        case "3":
            duration = 6
        default:
            break
        }
        
        let db0 = Firestore.firestore().collection("users").document(uidString)
        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(uidString)
        let db5 = Firestore.firestore().collection("users").document(uidString).collection("profithistory").document()
        let db6 = Firestore.firestore().collection("users").document(uidString).collection("profit").document("profit")
        
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).firestore.runTransaction({ (transaction, errorPointer) -> Any? in
            do {
//                let document0: DocumentSnapshot = try transaction.getDocument(db0)
//                let document: DocumentSnapshot = try transaction.getDocument(db)
                let document2: DocumentSnapshot = try transaction.getDocument(db6)
                
                var profit = document2.data()?["profit"] as! Int
                profit = profit + Int(0.72 * price)
                transaction.updateData(["subscription":true,"subscriptionlebel":secondFromRight,"date": Timestamp(date: product.expirationDate!)], forDocument: db)
                transaction.setData(["content": "\(commonprofileusername )がサブスクリプションを\(Int(duration))ヶ月分購入", "date": Timestamp(date: now0),"profit":0.72*price], forDocument: db5, merge: true)
                transaction.updateData(["profit":profit], forDocument: db6)
            } catch let error as NSError {
                errorPointer?.pointee = error
                
                return nil
            }
            return nil
        }, completion: {  (_, error) in
            if let error = error {
            } else {
//                Task{
//                    do {
//                        try await product.finish()
//                    } catch {
//                    }
//                }
            }
        })
    }
    
    
    func refundsubscription(product: Transaction) {
        Clock.sync(completion:  { [self] now, offset in
            if let newdate = now {
                refundsubscription2(now0: newdate,product:product)
        }else {
            return
       }
    })
    }
    
    func refundsubscription2(now0: Date, product: Transaction) {
        let string = product.productID
        let parts = string.split(separator: ".")
        guard let uidPart = parts.last else { return }
        let uidString = String(uidPart)
        let parts2 = string.components(separatedBy: ".")
        var secondFromRight = ""
        if parts2.count >= 2 {
            secondFromRight = parts2[parts2.count - 2]
        }
        var duration: CGFloat = 0
        switch secondFromRight {
        case "1":
            duration = 1
        case "2":
            duration = 3
        case "3":
            duration = 6
        default:
            break
        }
        
        let db0 = Firestore.firestore().collection("users").document(uidString)
        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(uidString)
        let db4 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("history").document()
        let db5 = Firestore.firestore().collection("users").document(uidString).collection("profithistory").document()
        let db6 = Firestore.firestore().collection("users").document(uidString).collection("profit").document("profit")
        
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).firestore.runTransaction({ (transaction, errorPointer) -> Any? in
            do {
                let document0: DocumentSnapshot = try transaction.getDocument(db0)
                let document: DocumentSnapshot = try transaction.getDocument(db)
                let document2: DocumentSnapshot = try transaction.getDocument(db6)
                
                var firstdate: Date!
                var date: Date!
                var restdate: Double!
                let price = NSDecimalNumber(decimal: product.price!).doubleValue
                if document.exists {
//                    if document.data()?.keys.contains("subscription") == true {
//                        let issubscription = document.data()?["subscription"] as! Bool
//                        if(!issubscription){
//                            return
//                        }
//                    }
                    if let rest = document.data()?["restdate"] as? Double{
                        restdate = rest
                    }else{
                        restdate = 0
                    }
                    if(restdate > 0){
                        date = now0 + restdate
                    }else{
                        date = now0
                    }
                }
                
                var profit = document2.data()?["profit"] as! Int
                profit = profit - Int(0.72 * price)
                transaction.updateData(["subscription":false,"date": Timestamp(date: date)], forDocument: db)
                transaction.setData(["content": "\(commonprofileusername )がサブスクリプションを\(Int(duration))ヶ月分返金", "date": Timestamp(date: now0),"profit":-0.72*price], forDocument: db5, merge: true)
                transaction.setData(["profit":profit], forDocument: db6, merge: true)
            } catch let error as NSError {
                errorPointer?.pointee = error
                
                return nil
            }
            return nil
        }, completion: { [self] (_, error) in
            if let error = error {
            } else {
            }
        })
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
                    guard let posts = posts else { return }
                    let filteredDocuments = posts.documents.filter { !blocklist.contains($0.data()["uid"] as? String ?? "") }
                    if posts.documents.isEmpty {
                        return
                    }
                    if let lastDocument = posts.documents.last {
                        self.firstDocumentSnapshot = lastDocument
                    }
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
    
    func purchasebysubscription(product: Transaction,exist:Bool) {
            Clock.sync(completion:  { [self] now, offset in
                if let newdate = now {
                    purchasebysubscription2(now0: newdate,product:product,exist:exist)
            }
        })
        }
    
    
    func purchasebysubscription2(now0: Date, product: Transaction,exist:Bool) {
        let string = product.productID
        let parts = string.split(separator: ".")
        guard let uidPart = parts.last else {
            return
        }
        let uidString = String(uidPart)
        let parts2 = string.components(separatedBy: ".")
        var secondFromRight = ""
        if parts2.count >= 2 {
            secondFromRight = parts2[parts2.count - 2]
        }
        var duration: CGFloat = 0
        switch secondFromRight {
        case "1":
            duration = 1
        case "2":
            duration = 3
        case "3":
            duration = 6
        default:
            break
        }
        
        let db0 = Firestore.firestore().collection("users").document(uidString)
        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(uidString)
        let db2 = Firestore.firestore().collection("users").document(uidString).collection("member").document("member")
        let db4 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("history").document()
        let db5 = Firestore.firestore().collection("users").document(uidString).collection("profithistory").document()
        let db6 = Firestore.firestore().collection("users").document(uidString).collection("profit").document("profit")
        let db7 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document("follow")
        let db8 = Firestore.firestore().collection("users").document(uidString).collection("follower").document("follower")
        
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).firestore.runTransaction({ (transaction, errorPointer) -> Any? in
            do {
                var firstdate: Date!
                var date: Date!
                var restdate: Int!
                let price = NSDecimalNumber(decimal: product.price!).doubleValue
                let document0: DocumentSnapshot = try transaction.getDocument(db0)
                let document2: DocumentSnapshot = try transaction.getDocument(db6)
                if(exist){
                    
                    
                    let document: DocumentSnapshot = try transaction.getDocument(db)
                    if document.data()?.keys.contains("firstdate") == true {
                        let timestamp2 = document.data()?["firstdate"] as! Timestamp
                        firstdate = timestamp2.dateValue()
                    } else {
                        firstdate = now0
                    }
                    let timestamp = document.data()?["date"] as! Timestamp
                    let timestampDate = timestamp.dateValue()
                    date = timestampDate
                    if document.data()?.keys.contains("restdate") == false {
                        restdate = Int(date.timeIntervalSince(now0))
                    }else{
                        restdate = document.data()?["restdate"] as! Int
                    }
                }else{
                    firstdate = now0
                    restdate = 0
                }
                
                var profit = document2.data()?["profit"] as! Int
                profit = profit + Int(0.72 * price)
                let name = document0.data()?["name"] as! String
                let whatiam = document0.data()?["whatiam"] as! String
                let imageurl = document0.data()?["imageurl"] as! String
                let profileimagepath = document0.data()?["profileimagepath"] as! String
                transaction.setData(["uid": uidString,"firstdate": Timestamp(date: firstdate),"subscription":true,"subscriptionlebel":secondFromRight,"restdate":restdate,"date": Timestamp(date: product.expirationDate!),"name": name ,"whatiam":whatiam,"imageurl":imageurl,"profileimagepath":profileimagepath], forDocument: db)
                transaction.setData([Auth.auth().currentUser!.uid: true], forDocument: db2, merge: true)
                transaction.setData(["content": "\(commonprofileusername )がサブスクリプションを\(Int(duration))ヶ月分更新", "date": Timestamp(date: now0),"profit":0.72*price], forDocument: db5, merge: true)
                transaction.setData(["profit":profit], forDocument: db6, merge: true)
                transaction.setData([uidString : true], forDocument: db7, merge: true)
                transaction.setData([Auth.auth().currentUser!.uid :true], forDocument: db8, merge: true)
            } catch let error as NSError {
                errorPointer?.pointee = error
                return nil
            }
            return nil
        }, completion: { (_, error) in
            if let error = error {
                
                
            } else {
                Task{
                    do {
                        try await product.finish()
                    } catch {
                    }
                }
            }
        })
    }
    
    
    
    
    func setuptabbar(){
        
        fixspace.frame = CGRect(x:0,y:screenHeight - tabBarHeight ,width:screenWidth,height: tabBarHeight)
        fixspace.backgroundColor = mainColor
        contentViewController.viewControllers[0].view.addSubview(fixspace)
        
        
        UITabBar.appearance().backgroundImage = UIImage()
        myTabBar.frame = CGRect(x:0,y:screenHeight - tabBarHeight,width:screenWidth,height:tabBarHeight )
        let image1 = UIImage(systemName: "house")?.withBaselineOffset(fromBottom: 20)
        let image2 = UIImage(systemName: "magnifyingglass")?.withBaselineOffset(fromBottom: 20)
        let image3 = UIImage(systemName: "note")?.withBaselineOffset(fromBottom: 20)
        let image4 = UIImage(systemName: "cart")?.withBaselineOffset(fromBottom: 20)
        //        let image5 = UIImage(systemName: "paperplane")?.withBaselineOffset(fromBottom: -5)
        let firstViewController:UITabBarItem = UITabBarItem(title: nil, image: image1, tag: 1)
        let secondViewController:UITabBarItem = UITabBarItem(title: nil, image: image2, tag: 2)
        let thirdViewController:UITabBarItem = UITabBarItem(title: nil, image: image3, tag: 3)
        let fourthViewController:UITabBarItem = UITabBarItem(title: nil, image: image4, tag: 4)
        //        let fifthViewController:UITabBarItem = UITabBarItem(title: nil, image: image5, tag: 5)
        
        myTabBar.items = [firstViewController, secondViewController,thirdViewController,fourthViewController]
        
        
        myTabBar.delegate = self
        myTabBar.unselectedItemTintColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        myTabBar.backgroundColor = mainColor
        contentViewController.viewControllers[0].view.addSubview(myTabBar)
        
        
        contentViewController.viewControllers[0].view.backgroundColor = mainColor
        contentViewController.viewControllers[0].navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "list.dash"), style: .plain, target: self, action: #selector(sidemenuBarButtonTapped(sender:)))
        addChild(contentViewController)
        view.addSubview(contentViewController.view)
        contentViewController.didMove(toParent: self)
        //        sidemenuViewController.view.backgroundColor = mainColor
        
        sidemenuViewController.delegate = self
        sidemenuViewController.startPanGestureRecognizing()
        
        
    }
    
    
    func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        contentViewController.viewControllers[0].navigationItem.titleView?.tintColor = .white
        switch item.tag{
        case 1:
            contentViewController.viewControllers[0].view.bringSubviewToFront(maintableview)
            contentViewController.viewControllers[0].view.bringSubviewToFront(fixspace)
            contentViewController.viewControllers[0].view.bringSubviewToFront(myTabBar)
            contentViewController.viewControllers[0].view.bringSubviewToFront(fixbutton)
            contentViewController.viewControllers[0].navigationItem.title = "ホーム"
            //            print("a")
            
        case 2:
            contentViewController.viewControllers[0].view.bringSubviewToFront(secondview)
            contentViewController.viewControllers[0].view.bringSubviewToFront(fixspace)
            contentViewController.viewControllers[0].view.bringSubviewToFront(myTabBar)
            contentViewController.viewControllers[0].navigationItem.title = "探す"
            //                secondview.bringSubviewToFront(secondviewtable.view)
            //            print("b")
            
            
        case 3:
            contentViewController.viewControllers[0].view.bringSubviewToFront(thirdview)
            contentViewController.viewControllers[0].view.bringSubviewToFront(fixspace)
            contentViewController.viewControllers[0].view.bringSubviewToFront(myTabBar)
            contentViewController.viewControllers[0].navigationItem.title = "一覧"
            
//            thirdviewcon.postdatafromfirebase()
            //            print("c")
            
        case 4:
            contentViewController.viewControllers[0].view.bringSubviewToFront(fourthview)
            contentViewController.viewControllers[0].view.bringSubviewToFront(fixspace)
            contentViewController.viewControllers[0].view.bringSubviewToFront(myTabBar)
            contentViewController.viewControllers[0].navigationItem.title = "コイン"
            
        case 5:
            contentViewController.viewControllers[0].view.bringSubviewToFront(fifthview)
            contentViewController.viewControllers[0].view.bringSubviewToFront(fixspace)
            contentViewController.viewControllers[0].view.bringSubviewToFront(myTabBar)
            contentViewController.viewControllers[0].navigationItem.title = ""
            
        default : return
            
        }
        
    }
    
    func setupsubviews(){
        secondview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        secondview.backgroundColor = mainColor
        contentViewController.viewControllers[0].view.addSubview(secondview)
        contentViewController.viewControllers[0].view.sendSubviewToBack(secondview)
        searchtext = search.searchtext
        qrcode = search.qrcode
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(goqrcode(_:)))
        qrcode.addGestureRecognizer(tapGesture)
        searchtable = search.searchtableview
        search.setupsearch()
        search.setupsearchtableview()
        search.view.addSubview(qrcode)
        search.view.addSubview(searchtext)
        search.view.addSubview(search.searchtableview)
        secondview.addSubview(search.view)
        
        thirdview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        thirdview.backgroundColor = mainColor
        contentViewController.viewControllers[0].view.addSubview(thirdview)
        contentViewController.viewControllers[0].view.sendSubviewToBack(thirdview)
//        thirdviewcon.viewDidLoad()
        thirdview.addSubview(thirdviewcon.view)
        
        fourthview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        fourthview.backgroundColor = mainColor
        contentViewController.viewControllers[0].view.addSubview(fourthview)
        contentViewController.viewControllers[0].view.sendSubviewToBack(fourthview)
        //        secondviewtable.viewDidLoad()
        fourthview.addSubview(secondviewtable.view)
        
        
        fifthview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        fifthview.backgroundColor = .purple
        contentViewController.viewControllers[0].view.addSubview(fifthview)
        contentViewController.viewControllers[0].view.sendSubviewToBack(fifthview)
        
        
        
    }
    
    
    func setupmaintableview(){
        maintableview.frame = CGRect(x: 0, y: screenWidth*0.21 + 10, width: screenWidth, height: screenHeight)
        maintableview.dataSource = self
        maintableview.delegate = self
        maintableview.backgroundColor = mainColor
        maintableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        maintableview.contentInset = UIEdgeInsets(top: 0,left: 0, bottom: screenWidth/2.5,right: 0)
        maintableview.tag = -1
        contentViewController.viewControllers[0].view.addSubview(maintableview)
        contentViewController.viewControllers[0].view.bringSubviewToFront(fixspace)
        contentViewController.viewControllers[0].view.bringSubviewToFront(myTabBar)
        contentViewController.viewControllers[0].view.bringSubviewToFront(fixbutton)
        myTabBar.selectedItem = myTabBar.items![0]
        
        self.setupsubviews()
        
    }
    
    func nofollowlabel(){
        
        nofollowtext.frame = CGRect(x: 0, y: screenHeight/2 - 10 - (screenWidth*0.21 + 10), width: screenWidth, height: 20)
        
        nofollowtext.text = "最新の投稿が表示されます"
        nofollowtext.textColor = .gray
        nofollowtext.isUserInteractionEnabled = false
        nofollowtext.textAlignment = .center
        //        nofollowtext.numberOfLines = 0
        maintableview.addSubview(nofollowtext)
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

    
    
    
    @objc  func goqrcode(_ sender : UITapGestureRecognizer) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "showqrcode")
        let nav = UINavigationController(rootViewController: viewController)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true, completion: nil)
    }
    
    @objc private func sidemenuBarButtonTapped(sender: Any) {
        showSidemenu(animated: true)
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
        
        let type = self.documents[indexPath.row].get("type") as? String
        var type0 = ""
        switch type{
        case "post":
            type0 = "posts"
        case "work":
            type0 = "works"
        case "video":
            type0 = "movie"
        default :
            break
        }
        let selected = sender.isSelected
        let db = Firestore.firestore()
        let documentRef = db.collection("home").document(self.documents[indexPath.row].documentID)
        let documentRef2 = db.collection("users").document(uid).collection(type0).document(self.documents[indexPath.row].documentID)
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            do{
//                let document: DocumentSnapshot = try transaction.getDocument(documentRef3)
                let document2: DocumentSnapshot = try transaction.getDocument(documentRef)
                guard var newlikes = document2.get("likes") as? Int else{
                    return
                }
                if(selected){
                    newlikes = newlikes + 1
                }else{
                    newlikes = newlikes - 1
                }
                
                if let likedBy = document2.get("likedBy") as? [String: Bool],let likebool = likedBy[Auth.auth().currentUser!.uid]{
                    if(likebool != selected){
                        transaction.updateData(["likes": newlikes], forDocument: documentRef)
                        transaction.updateData(["likes": newlikes], forDocument: documentRef2)
                        var likedBy = document2.get("likedBy") as? [String: Bool] ?? [:]
                        likedBy[Auth.auth().currentUser!.uid] = selected
                        transaction.updateData(["likedBy": likedBy], forDocument: documentRef)
                        transaction.updateData(["likedBy": likedBy], forDocument: documentRef2)
                    }
                }else{
                    transaction.updateData(["likes": newlikes], forDocument: documentRef)
                    transaction.updateData(["likes": newlikes], forDocument: documentRef2)
                    var likedBy = document2.get("likedBy") as? [String: Bool] ?? [:]
                    likedBy[Auth.auth().currentUser!.uid] = selected
                    transaction.updateData(["likedBy": likedBy], forDocument: documentRef)
                    transaction.updateData(["likedBy": likedBy], forDocument: documentRef2)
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


    
    func gopost() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "Postviewcontroller")
        let nav = UINavigationController(rootViewController: viewController)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true, completion: nil)
        
    }
    
    func gopostvideo() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "Postvideoviewcontroller")
        let nav = UINavigationController(rootViewController: viewController)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true, completion: nil)
        
    }
    
    func gopostworks() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "Postworksviewcontroller")
        let nav = UINavigationController(rootViewController: viewController)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true, completion: nil)
        
    }
    
//    func moveprofile() {
//        navigationController?.popViewController(animated: true)
//        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//        let viewController = storyBoard.instantiateViewController(withIdentifier: "profileViewController") as! profileViewController
//        let navigationController = UINavigationController(rootViewController: viewController)
//        navigationController.modalPresentationStyle = .fullScreen
//        let transition = CATransition()
//        transition.duration = 0.4
//        transition.type = .push
//        transition.subtype = .fromRight
//        //        view.window!.layer.add(transition, forKey: kCATransition)
//        present(navigationController, animated: false, completion: nil)
//        
//    }
    
    
    private func showSidemenu(contentAvailability: Bool = true, animated: Bool) {
        if isShownSidemenu { return }
        
        addChild(sidemenuViewController)
        sidemenuViewController.view.autoresizingMask = .flexibleHeight
        sidemenuViewController.view.frame = contentViewController.view.bounds
        view.insertSubview(sidemenuViewController.view, aboveSubview: contentViewController.view)
        sidemenuViewController.didMove(toParent: self)
        if contentAvailability {
            sidemenuViewController.showContentView(animated: animated)
        }
    }
    
    private func hideSidemenu(animated: Bool) {
        if !isShownSidemenu { return }
        
        sidemenuViewController.hideContentView(animated: animated, completion: { (_) in
            self.sidemenuViewController.willMove(toParent: nil)
            self.sidemenuViewController.removeFromParent()
            self.sidemenuViewController.view.removeFromSuperview()
        })
    }
    
    
    
    func getfromfirebase(){
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).getDocument(){ (data , error) in
            if error != nil {
                return
            }else{
                commonprofileusername = data?.get("name") as! String
                let imageurl = data?.get("imageurl") as! String
                commonprofileimagepath = data?.get("profileimagepath") as! String
                commonwhatiam = data?.get("whatiam") as! String
                commonmembercoin = data?.get("membercoin") as! [Int]
                if imageurl != ""{
                    if let url = URL(string: imageurl) {
                        URLSession.shared.dataTask(with: url) { (data, response, error) in
                            guard let imageData = data else { return }
                            
                            DispatchQueue.main.async {
                                if let image = UIImage(data: imageData){
                                    commonprofileimage = image
                                }
                            }
                        }.resume()
                    }
                }
            }
        }
    }
    
    func setupfixbutton(){
        let fixbuttonimage = UIImageView()
        fixbuttonimage.image = UIImage(systemName: "plus")
        fixbuttonimage.tintColor = .white
        fixbuttonimage.frame = CGRect(x: screenWidth/28, y: screenWidth/28, width: screenWidth/14, height: screenWidth/14)
        fixbutton.addSubview(fixbuttonimage)
        fixbutton.frame = CGRect(x: screenWidth/1.25, y: screenHeight - tabBarHeight - screenWidth/4, width: screenWidth/7, height: screenWidth/7)
        fixbutton.layer.cornerRadius = screenWidth/14
        fixbutton.backgroundColor = .systemBlue
        contentViewController.viewControllers[0].view.addSubview(fixbutton)
        //        fixbutton.tintColor = UIColor(.accentColor)
        fixbutton.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.chosepost))
        tap.delegate = self
        tap.numberOfTapsRequired = 1
        fixbutton.addGestureRecognizer(tap)
    }
    
    @objc func report(_ sender : UIButton){
        let alert = UIAlertController(title: "報告", message: "", preferredStyle: .actionSheet)//←ここを変更
        let report = UIAlertAction(title: "この投稿を報告する", style: .destructive) { [self] (action) in
            
            Firestore.firestore().collection("report").document().setData(
                [   "reporteduid" :documents[sender.tag].get("uid") as! String,
                    "wayuid":documents[sender.tag].get("uid") as! String,
                    "waycollection" : "posts",
                    "documentid" : documents[sender.tag].documentID
                ]
            ){_ in
                let alert: UIAlertController = UIAlertController(title: "情報", message: "報告が完了しました", preferredStyle:  UIAlertController.Style.alert)
                
                let defaultAction: UIAlertAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler:{
                    (action: UIAlertAction!) -> Void in
                    //                        print("OK")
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
                guard let uid = self.documents[sender.tag].data()["uid"] as? String else{
                    return
                }
                let type = self.documents[sender.tag].data()["type"] as? String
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
                let db4 = Firestore.firestore().collection("users").document(uid).collection(type0).document(self.documents[sender.tag].documentID).collection("reply")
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
                Firestore.firestore().collection("home").document(self.documents[sender.tag].documentID).delete()
                Firestore.firestore().collection("users").document(uid).collection(type0).document(self.documents[sender.tag].documentID).delete(){_ in
                    if let type = self.documents[sender.tag].data()["type"] as? String{
                        subpostnum(type:type)
                    }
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
    
    func subpostnum(type : String) {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("User not logged in")
            return
        }
        var type0 = ""
            switch type{
            case "post":
                type0 = "publicpostnum"
            case "work":
                type0 = "publicworkspostnum"
            case "video":
                type0 = "publicvideopostnum"
            default :
                break
            }

        let userDocRef = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid)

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
                if let num = document.data()?[type0] as? Int {
                    if(num != 0){
                        updateData[type0] = num - 1
                    }else{
                        updateData[type0] = 0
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
    
    @objc func chosepost(_ sender : UIButton){
        let alert = UIAlertController(title: "選択", message: "投稿する種類を選んでください", preferredStyle: .actionSheet)//←ここを変更
        let post = UIAlertAction(title: "通常投稿", style: .default) { [self] (action) in
            gopost()
            //            if let user = Auth.auth().currentUser, user.isAnonymous == false {
            //                gopost()
            //            }else{
            //                verifiedview.view.isHidden = false
            //                verifiedview.onlyEmailVerified()
            //            }
            
        }
        
        let video = UIAlertAction(title: "動画", style: .default) { [self] (action) in
            gopostvideo()
            //            if let user = Auth.auth().currentUser, user.isAnonymous == false {
            //                gopostvideo()
            //            }else{
            //                verifiedview.view.isHidden = false
            //                verifiedview.onlyEmailVerified()
            //            }
            
        }
        let works = UIAlertAction(title: "作品", style: .default) { [self] (action) in
            gopostworks()
            //            if let user = Auth.auth().currentUser, user.isAnonymous == false {
            //                gopostworks()
            //            }else{
            //                verifiedview.view.isHidden = false
            //                verifiedview.onlyEmailVerified()
            //            }
        }
        let cancel = UIAlertAction(title: "キャンセル", style: .cancel) { (acrion) in
        }
        alert.addAction(cancel)
        alert.addAction(post)
        alert.addAction(video)
        alert.addAction(works)
        present(alert, animated: true, completion: nil)
    }
    
    func cantalart(){
        let alert = UIAlertController(title: "エラー", message: "投稿できませんでした", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
            //            self.dismiss(animated: true, completion: nil)
        }
        alert.addAction(ok)
        //ここまで追加
        self.present(alert, animated: true, completion: nil)
    }
    
    func finish(){
        let alert = UIAlertController(title: "情報", message: "投稿が完了しました", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
        }
        alert.addAction(ok)
        //ここまで追加
        self.present(alert, animated: true, completion: nil)
    }
    
    func alert(){
        let alert = UIAlertController(title: "エラー", message: "存在しないユーザーです", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
        }
        alert.addAction(ok)
        //ここまで追加
        self.present(alert, animated: true, completion: nil)
    }
    
//    func test(){
//        var test = ""
//        if let string = universalurl{
//            test = string.absoluteString
//        }else{
//            test = "nil"
//        }
//        let alert = UIAlertController(title: "エラー", message: test, preferredStyle: .alert)
//        //ここから追加
//        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
//        }
//        alert.addAction(ok)
//        //ここまで追加
//        self.present(alert, animated: true, completion: nil)
//    }
    
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    
    
}

extension MainViewController: SideViewControllerDelegate {
    func parentViewControllerForSidemenuViewController(_ sidemenuViewController: SideViewController) -> UIViewController {
        return self
    }
    
    func shouldPresentForSidemenuViewController(_ sidemenuViewController: SideViewController) -> Bool {
        /* You can specify sidemenu availability */
        return true
    }
    
    func sidemenuViewControllerDidRequestShowing(_ sidemenuViewController: SideViewController, contentAvailability: Bool, animated: Bool) {
        showSidemenu(contentAvailability: contentAvailability, animated: animated)
        
    }
    
    func sidemenuViewControllerDidRequestHiding(_ sidemenuViewController: SideViewController, animated: Bool) {
        hideSidemenu(animated: animated)
    }
    
    func sidemenuViewController(_ sidemenuViewController: SideViewController, didSelectItemAt indexPath: IndexPath) {
        hideSidemenu(animated: true)
    }
}




extension MainViewController: UITableViewDataSource {
    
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
        if(self.documents[indexPath.row].get("uid") as! String == Auth.auth().currentUser!.uid){
            reportbutton.addTarget(self,action: #selector(deletepost),
                                   for: UIControl.Event.touchUpInside)
        }else{
            reportbutton.addTarget(self,action: #selector(report),
                                   for: UIControl.Event.touchUpInside)
        }
        cell.contentView.addSubview(reportbutton)
        
        let uid = self.documents[indexPath.row].get("uid") as! String
        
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
        
//        let reportbutton = UIButton()
//        reportbutton.frame = CGRect(x: screenWidth*14/15 - 20, y: screenWidth/20  - 10, width: 30, height: 30)
//        let reportimage = UIImageView(image: UIImage(systemName: "ellipsis"))
//        reportimage.frame = CGRect(x: 0, y: 0, width: 25, height: 7)
//        reportimage.center = CGPoint(x: 15, y: 15)
//        reportimage.tintColor = .gray
//        reportbutton.addSubview(reportimage)
//        reportbutton.tag = indexPath.row
        //        reportbutton.backgroundColor = .red
        
//        if(self.documents[indexPath.row].get("uid") as! String == Auth.auth().currentUser!.uid){
//            reportbutton.addTarget(self,action: #selector(deletepost),
//                                   for: UIControl.Event.touchUpInside)
//        }else{
//            reportbutton.addTarget(self,action: #selector(report),
//                                   for: UIControl.Event.touchUpInside)
//        }
//        cell.contentView.addSubview(reportbutton)
//        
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
    
    
    
    cell.textLabel?.textColor = self.subcolor
    cell.backgroundColor = .clear
    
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




extension MainViewController: UITableViewDelegate {
    
    // セルがタップされたときの処理を書く
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        self.view.endEditing(true)
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "replyviewcontroller") as! replyviewcontroller
        viewController.topdocument = self.documents[indexPath.row]
        viewController.from = "main"
        if let containerView = self.cointexts[self.documents[indexPath.row].documentID] {
            for subview in containerView.subviews {
                if let button = subview as? UIButton, button.tag == 100 {
                    viewController.topheart = button
                }
            }
        }
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        self.present(navigationController, animated: true, completion: nil)
        
        
        return
    }


    // スクロールしたときの処理を書く
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        self.view.bringSubviewToFront(keyboardview)
        if isFetchingMoreData {
            // もうデータを取得中なので、何もしない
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
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        // 適当な高さ
        return tabbarheight
    }
    
}

extension MainViewController: UIScrollViewDelegate {
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if(scrollView.tag != -1){
            self.postpagecontrols[scrollView.tag]!.currentPage = Int(Int(scrollView.contentOffset.x) / Int(scrollView.frame.width))
        }
    }
    
    
    
}




extension MainViewController: UITextFieldDelegate {
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField.text == placeholder {
            textField.text = ""
            textField.textColor = .white
        }
        return true
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        if textField.text!.isEmpty {
            textField.textColor = .gray
            textField.text = placeholder
        }
        return true
    }
    
    
}


class EmailVerifiedViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.isHidden = true
    }
    
    
    
    func onlyEmailVerified() {
        let overlayView = UIView(frame: CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight))
        overlayView.backgroundColor = UIColor(white: 0, alpha: 0.4)
        
        let contentView = UIView(frame: CGRect(x: screenWidth / 6, y: screenHeight * 2 / 5, width: screenWidth / 1.5, height: screenHeight / 5))
        contentView.backgroundColor = UIColor(white: 1, alpha: 1)
        contentView.layer.cornerRadius = contentView.frame.width/16
        overlayView.addSubview(contentView)
        self.view.addSubview(overlayView)

        
        setupCancelButton(contentView)
        setsignin(contentView)
        setdetail(contentView)
    }
    
    func onlyEmailVerified2() {
        let overlayView = UIView(frame: CGRect(x: 0, y: -screenWidth/1.5, width: screenWidth, height: screenHeight))
        overlayView.backgroundColor = UIColor(white: 0, alpha: 0.4)
        
        let contentView = UIView(frame: CGRect(x: screenWidth / 6, y: screenHeight * 2 / 5, width: screenWidth / 1.5, height: screenHeight / 5))
        contentView.backgroundColor = UIColor(white: 1, alpha: 1)
        contentView.layer.cornerRadius = contentView.frame.width/16
        overlayView.addSubview(contentView)
        self.view.addSubview(overlayView)

        
        setupCancelButton(contentView)
        setsignin(contentView)
        setdetail(contentView)
    }
    
    func setupCancelButton(_ contentView: UIView) {
        let cancelButton = UIButton(type: .system)
        cancelButton.isEnabled = true
        cancelButton.frame = CGRect(x: 0, y: contentView.frame.height * 3 / 4, width: contentView.frame.width / 2, height: contentView.frame.height / 4)
        cancelButton.setTitle("キャンセル", for: .normal)
        cancelButton.setTitleColor(.black, for: .normal)
        cancelButton.addTarget(self, action: #selector(cancel), for: .touchUpInside)
        cancelButton.addBorder(width: 0.5, color: .black, position: .top)
        cancelButton.addBorder(width: 0.5, color: .black, position: .right)
        contentView.addSubview(cancelButton)
    }
    
    func setsignin(_ contentView: UIView) {
        let purchaseButton = UIButton(type: .system)
        purchaseButton.isEnabled = true
        purchaseButton.frame = CGRect(x: contentView.frame.width / 2, y: contentView.frame.height * 3 / 4, width: contentView.frame.width / 2, height: contentView.frame.height / 4)
        purchaseButton.setTitle("サインイン", for: .normal)
        purchaseButton.setTitleColor(.black, for: .normal)
        purchaseButton.addTarget(self, action: #selector(signin), for: .touchUpInside)
        purchaseButton.addBorder(width: 0.5, color: .black, position: .top)
        contentView.addSubview(purchaseButton)
    }
    
    func setdetail(_ contentView: UIView) {
        let detail = UILabel()
        detail.textAlignment = .center
        detail.font = UIFont.systemFont(ofSize: contentView.frame.width/20)
        detail.textColor = .black
        detail.numberOfLines = 0
        if let user = Auth.auth().currentUser, user.isAnonymous == true {
            detail.text = "このコンテンツはサインインすると利用できます。"
        }else{
            detail.text = "メール認証済みの場合はもう一度パスワードの入力をしてください"
        }
        
        let maxSize = CGSize(width: contentView.frame.width/6*4, height: CGFloat.greatestFiniteMagnitude)
        let size = detail.sizeThatFits(maxSize)
        let height = size.height
        detail.frame = CGRect(x: contentView.frame.width/6, y: contentView.frame.height*3/8 - height/2, width: contentView.frame.width/6*4, height: height)
        contentView.addSubview(detail)
    }
    
    @objc func cancel() {
        view.subviews.forEach { $0.removeFromSuperview() }
        self.view.isHidden = true
        var subviews = self.view.subviews
        for subview in subviews {
            subview.removeFromSuperview()
        }
    }
    
    @objc func signin() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "Secondview") as! Secondview
        if let user = Auth.auth().currentUser, user.isAnonymous == false {
            viewController.email.text = Auth.auth().currentUser?.email
            viewController.view.layer.cornerRadius = 40.0
            viewController.view.backgroundColor = UIColor(red: 26/255, green: 30/255, blue: 50/255, alpha: 1)
        }
        present(viewController, animated: true)
        self.view.isHidden = true
        var subviews = self.view.subviews
        for subview in subviews {
            subview.removeFromSuperview()
        }
        //        else {
        //            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        //            let viewController = storyBoard.instantiateViewController(withIdentifier: "Isverified") as! Isverified
        //            let navigationController = UINavigationController(rootViewController: viewController)
        //
        //            navigationController.modalPresentationStyle = .fullScreen
        //            let transition = CATransition()
        //            transition.duration = 0.4
        //            transition.type = .push
        //            transition.subtype = .fromRight
        //            view.window!.layer.add(transition, forKey: kCATransition)
        //            present(navigationController, animated: false, completion: nil)
        //            self.view.isHidden = true
        //        }
        
    }
}




