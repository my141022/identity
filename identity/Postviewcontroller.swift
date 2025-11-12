//
//  Postviewcontroller.swift
//  identity
//
//  Created by 森脇悠太 on 2022/09/01.
//

import UIKit
import AVKit
import DKImagePickerController
import Photos
import PhotosUI
import Firebase
import FirebaseAuth
import FirebaseFirestore
import PKHUD
import Foundation
import FirebaseStorage
import Network
import Kronos







class Postviewcontroller: UIViewController,UIScrollViewDelegate,UIGestureRecognizerDelegate,PHPickerViewControllerDelegate  {
    
    var maxWordCount: Int = 150 //最大文字数
    var wordCountLabel = UILabel()
    let placeholder = "テキストを入力"
    let pickerimage = UIImageView()
    let postscrollview = UIScrollView()
    let CommitBtn = UIButton(frame:CGRect.init(x: screenWidth/3 - 25, y: 0, width: 50, height: 50))
    let CommitBtn2 = UIButton(frame:CGRect.init(x: screenWidth/3*2 - 25, y: 0, width: 50, height: 50))
    var num = 0
    let imagediff = screenWidth*0.05
    var textviewheight = screenWidth*0.05
    var fitssize : CGSize!
    var asset : AVURLAsset!
    var playerItem : AVPlayerItem!
    var videoPlayer = AVPlayer()
    let posttext = UITextView()
    var images: Array<UIImage> = []
    let capturingTime: CMTime =  CMTimeMake(value: 0, timescale: 1)
    var imageGenerator: AVAssetImageGenerator!
    var cgImage: CGImage!
    var pathString = ""
    var newurl : URL!
    let grobalsemaphore = DispatchSemaphore(value: 0)
    
    enum Picker{
        case image
        case video
    }
    var picked : Picker!
    
    enum Seter{
        case image
        case video
        case no
    }
    var seter : Seter!
    
    
    
    override func viewDidLoad() {
        
        if #available(iOS 15.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            // NavigationBarの背景色の設定
            appearance.backgroundColor = mainColor
            // NavigationBarのタイトルの文字色の設定
            appearance.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
            self.navigationController?.navigationBar.standardAppearance = appearance
            self.navigationController?.navigationBar.scrollEdgeAppearance = appearance
        }
        
        super.viewDidLoad()
        let audioSession: AVAudioSession = AVAudioSession.sharedInstance()
        try! audioSession.setCategory(AVAudioSession.Category.playback)
        view.backgroundColor = mainColor
        setupnavigationbar()
        setupposttext()
        setupscrollview()
        
        
        
        
    }
    
    
    
    
    
    @objc func setupimagephpicker(){
        if(seter != .video){
            picked = .image
            var configuration = PHPickerConfiguration()
            configuration.selectionLimit = 10 // 選択上限。0にすると無制限に。
            configuration.filter = .images // 取得できるメディアの種類。
            //            configuration.preferredAssetRepresentationMode = .compatible
            
            // configuration.filter = .any([.videos,livePhotos]) // 複数種類メディア
            let picker = PHPickerViewController(configuration: configuration)
            picker.delegate = self
            present(picker, animated: true)
        }
    }
    
    @objc func setupmoviephpicker(){
        if(seter != .image){
            picked = .video
            var configuration = PHPickerConfiguration()
            //            configuration.preferredAssetRepresentationMode = .compatible
            configuration.selectionLimit = 1
            configuration.preferredAssetRepresentationMode = .current
            
            configuration.filter = .videos // 取得できるメディアの種類。
            let picker = PHPickerViewController(configuration: configuration)
            picker.delegate = self
            present(picker, animated: true)
        }
    }
    
    
    
    func setupposttext(){
        
        posttext.frame = CGRect(x:screenWidth/15, y:screenWidth/7, width: screenWidth*13/15, height: screenWidth * 0.1)
        posttext.font = UIFont.systemFont(ofSize: screenWidth * 0.05)
        posttext.delegate = self
        posttext.textColor = .white
        posttext.autocorrectionType = .yes
        posttext.keyboardType = .default
        posttext.returnKeyType = .default
        posttext.autocorrectionType = .no
        posttext.becomeFirstResponder()
        posttext.backgroundColor = mainColor
        
        
        let Custombar = UIView(frame: CGRect.init(x: 0, y: 0, width: screenWidth, height: 50))
        Custombar.backgroundColor = mainColor
        
        CommitBtn.setImage(UIImage(systemName: "camera"), for: .normal)
        CommitBtn.addTarget(self, action:#selector(setupimagephpicker), for: .touchUpInside)
        Custombar.addSubview(CommitBtn)
        
        CommitBtn2.setImage(UIImage(systemName: "play.rectangle"), for: .normal)
        CommitBtn2.addTarget(self, action:#selector(setupmoviephpicker), for: .touchUpInside)
        Custombar.addSubview(CommitBtn2)
        posttext.inputAccessoryView = Custombar
        posttext.delegate = self
        self.view.addSubview(posttext)
        
        wordCountLabel.frame = CGRect(x:screenWidth/1.1, y:screenWidth/7, width: screenWidth/10, height: screenHeight/25)
        wordCountLabel.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
        wordCountLabel.text = String(maxWordCount)
        posttext.text = placeholder
        wordCountLabel.backgroundColor = mainColor
        self.view.addSubview(wordCountLabel)
        
    }
    
    
    func setupscrollview(){
        postscrollview.frame = CGRect(x:screenWidth/15, y:screenWidth/7 + screenWidth*0.05 + 20, width: screenWidth*13/15, height: screenHeight/3)
        postscrollview.backgroundColor = mainColor
        postscrollview.delegate = self
        postscrollview.isPagingEnabled = true
        postscrollview.showsHorizontalScrollIndicator = false
        self.view.addSubview(postscrollview)
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.keyboardhide))
        tap.delegate = self
        tap.numberOfTapsRequired = 1
        postscrollview.addGestureRecognizer(tap)
    }
    
    
    @objc func backhome(_ sender : Any) {
        
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func finishpost(){
        let alert: UIAlertController = UIAlertController(title: "アラート", message: "どこに投稿しますか？", preferredStyle: UIAlertController.Style.alert)
        
        let defaultAction1: UIAlertAction = UIAlertAction(title: "一般公開", style: UIAlertAction.Style.default, handler:{ (action: UIAlertAction!) -> Void in
            self.dismiss(animated: true, completion: nil)
            if(self.seter == .video){
                self.posttextmovie(k: 0)
            }else{
                self.posttextimage(k: 0)
            }
        })
        
        let defaultAction2: UIAlertAction = UIAlertAction(title: "会員のみ", style: UIAlertAction.Style.default, handler:{ (action: UIAlertAction!) -> Void in
            self.dismiss(animated: true, completion: nil)
            if(self.seter == .video){
                self.posttextmovie(k:1)
            }else{
                self.posttextimage(k: 1)
            }
        })
        
        let cancelAction: UIAlertAction = UIAlertAction(title: "キャンセル", style: UIAlertAction.Style.cancel, handler:{ (action: UIAlertAction!) -> Void in
        })
        
        alert.addAction(cancelAction)
        alert.addAction(defaultAction1)
        alert.addAction(defaultAction2)
        
        present(alert, animated: true, completion: nil)
        
        
    }
    
    @objc func govideo(){
        self.playerItem = AVPlayerItem(asset: (self.asset)!)
        self.videoPlayer = AVPlayer(playerItem: self.playerItem)
        let playerView = AVPlayerViewController()
        playerView.player = self.videoPlayer
        //                    let audioSession = AVAudioSession.sharedInstance()
        //                    try audioSession.setCategory(.playback)
        self.present(playerView, animated: true)
    }
    
    
    @objc func tapView(_ sender : UITapGestureRecognizer) {
        self.images.remove(at: (sender.view?.tag)!)
        addimage()
        if(self.images.count == 0){
            self.seter = .no
            //            self.newurl =
            self.CommitBtn.tintColor = nil
            self.CommitBtn2.tintColor = nil
        }
        
        
    }
    
    
    func setupnavigationbar(){
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "キャンセル", style: .done, target: self, action: #selector(backhome(_:)))
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "投稿", style: .done, target: self, action: #selector(finishpost))
        
        
        self.navigationController?.navigationBar.barTintColor = mainColor
        self.navigationController?.navigationBar.isTranslucent = false
        let navBarTitleView = UIView(frame: CGRect(x: 0, y: 0, width: screenWidth, height: 50))
        navBarTitleView.backgroundColor = mainColor
        self.navigationItem.titleView = navBarTitleView
    }
    
    func removeAllSubviews(parentView: UIScrollView){
        DispatchQueue.main.async{
            let subviews = parentView.subviews
            for subview in subviews {
                subview.removeFromSuperview()
            }
        }
    }
    
    
    
    func cantalart(){
        let alert = UIAlertController(title: "エラー", message: "投稿できませんでした", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
            self.dismiss(animated: true, completion: nil)
        }
        alert.addAction(ok)
        //ここまで追加
        present(alert, animated: true, completion: nil)
    }
    
    
    func posttextimage(k : Int){
        var postdata : [String : Any] = [:]
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "com.sample")
        
        monitor.pathUpdateHandler = { path in
            if path.status == .satisfied {
            } else {
                DispatchQueue.main.sync {
                    storyboardclass.cantalart()
                    //                    return
                }
            }
        }
        monitor.start(queue: queue)
        
        var db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("posts").document()
        var dbhome = Firestore.firestore().collection("home").document(db.documentID)
        postdata["release"] = "general"
        if(k == 1){
            db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("composts").document()
            postdata["release"] = "member"
        }
        
        print("7")
        if(self.wordCountLabel.text == "\(maxWordCount)"){
            if(self.images.count == 0){
                storyboardclass.cantalart()
                return
            }
            self.posttext.text! = ""
        }
        Clock.sync(completion:  { [self] now, offset in
            if let now = now{
                let currentTimeStampInSecond = Int64(floor(now.timeIntervalSince1970 * 1000*(-1)))
                let storage = Storage.storage()
                let reference = storage.reference()
                
                postdata["posttext"] = self.posttext.text!
                postdata["date"] = Timestamp(date: now)
                postdata["uid"] = Auth.auth().currentUser!.uid
                postdata["likes"] = 0
                postdata["coin"] = 0
                postdata["canapp"] = "canapp"
                postdata["comment"] = 0
                postdata["interested"] = []
                postdata["type"] = "post"
                postdata["score"] = 0
                postdata["impression"] = 0
                postdata["bought"] = 0
                
                var n = 0
                if(images.count == 0){
                    db.setData(postdata){ error in
                        if error != nil {
                            storyboardclass.cantalart()
                            return
                        }else{
                            addpostnum(k: k)
                            if(k==0){
                                dbhome.setData(postdata){ error in
                                    if error != nil {
                                        storyboardclass.cantalart()
                                        return
                                    }else{
                                        storyboardclass.finish()
                                        return
                                    }
                                }
                            }else{
                                storyboardclass.finish()
                                return
                            }
                        }
                    }
                }
                DispatchQueue.global().async{ [self] in
                    for i in  0 ..< (images.count){
                        var path = ""
                        if(k==0){
                            path = "\(String(Auth.auth().currentUser!.uid))/post/\(currentTimeStampInSecond)/\(i).png"
                        }else if(k==1){
                            path = "\(String(Auth.auth().currentUser!.uid))/compost/\(currentTimeStampInSecond)/\(i).png"
                        }
                        
                        let imageRef = reference.child(path)
                        let resizedPicture: UIImage = (images[i].resize(targetSize: CGSize(width: (images[i].size.width) / 5, height: (images[i].size.height) / 5)))
                        let data = resizedPicture.jpegData(compressionQuality: 0.5)
                        
                        let uploadTask = imageRef.putData(data!)
                        
                        
                        uploadTask.observe(.success) { _ in
                            print("2")
                            imageRef.downloadURL { [self] url, error in
                                print("3")
                                if let url = url {
                                    print("4")
                                    let downloadURL = url.absoluteString
                                    print("i:",i)
                                    postdata["imageurl\(i)"] = downloadURL
                                    n = n + 1
                                    if(n == images.count){
                                        db.setData(postdata){ error in
                                            if error != nil {
                                                storyboardclass.cantalart()
                                                return
                                            }else{
                                                addpostnum(k: k)
                                                if(k==0){
                                                    dbhome.setData(postdata){ error in
                                                        if error != nil {
                                                            storyboardclass.cantalart()
                                                            return
                                                        }else{
                                                            storyboardclass.finish()
                                                            return
                                                        }
                                                        
                                                    }
//                                                    posttofollower(postdata)
                                                }else{
                                                    storyboardclass.finish()
                                                    return
                                                }
                                                
                                            }
                                        }

                                    }
                                    
                                }
                                
                            }
                        }
                        uploadTask.observe(.failure) { snapshot in
                            print("失敗")
                            storyboardclass.cantalart()
                            return
                        }
                        
                    }
                }
            }
        })
        
    }
    
    func posttofollower(postdata: [String:Any]){
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follower").document("follower").getDocument(){ [self] (document , error) in
            if error != nil {
                return
            }else{
                if let document = document,document.exists,let data = document.data() as? [String:Bool]{
                    let followers = data.filter { $0.value }.map { $0.key }
                    var db:DocumentReference!
                    for follower in followers {
                        db = Firestore.firestore().collection("users").document(follower).collection("followpost").document()
                        db.setData(postdata)
                    }
                }
            }
        }
    }
    
    func addpostnum(k: Int) {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("User not logged in")
            return
        }

        let userDocRef = Firestore.firestore().collection("users").document(userId)

        userDocRef.getDocument { (document: DocumentSnapshot?, error: Error?) in
            if let error = error {
                print("Error getting document: \(error)")
                return
            }

            guard let document = document, document.exists else {
                // ドキュメントが存在しない場合、新しいデータを作成します
                if k == 0 {
                    userDocRef.setData(["publicpostnum": 1], merge: true)
                } else if k == 1 {
                    userDocRef.setData(["memberpostnum": 1], merge: true)
                }
                return
            }

            // ドキュメントが存在する場合
            var updateData: [String: Any] = [:]

            if k == 0 {
                if let publicpostnum = document.data()?["publicpostnum"] as? Int {
                    updateData["publicpostnum"] = publicpostnum + 1
                } else {
                    updateData["publicpostnum"] = 1
                }
            } else if k == 1 {
                if let memberpostnum = document.data()?["memberpostnum"] as? Int {
                    updateData["memberpostnum"] = memberpostnum + 1
                } else {
                    updateData["memberpostnum"] = 1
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

    
    
    
    func posttextmovie(k : Int){
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "com.sample")
        
        monitor.pathUpdateHandler = { path in
            if path.status == .satisfied {
            } else {
                DispatchQueue.main.sync {
                    storyboardclass.cantalart()
                    return
                }
            }
        }
        monitor.start(queue: queue)
        
        var db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("posts").document()
        var dbhome = Firestore.firestore().collection("home").document(db.documentID)
        if(k == 1){
            db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("composts").document()
        }
        if(self.wordCountLabel.text == "\(maxWordCount)"){
            if(self.images.count == 0){
                storyboardclass.cantalart()
                return
            }
            self.posttext.text! = ""
        }
        Clock.sync(completion:  { [self] now, offset in
            if let now = now{
                let currentTimeStampInSecond = Int64(floor(now.timeIntervalSince1970 * 1000*(-1)))
                if let url = self.newurl{
                    compressVideo(inputURL: url) { [self]compressedURL in
                        guard let compressedURL = compressedURL else {
                            print("nonono")
                            return
                        }
                        print(compressedURL)
                        uploadmovie(k:k,now:now,url:compressedURL){ movieurl in
                            if let movieurl = movieurl{
                                print(movieurl)
                                db.setData(["posttext" : self.posttext.text!,
                                            "date" : Timestamp(date: now),
                                            "uid" : Auth.auth().currentUser!.uid,
                                            "movieurl": movieurl,
                                            "likes": 0,
                                            "canapp": "canapp",
                                            "comment" : 0,
                                            "interested" : [],
                                            "type" : "post",
                                            "score" : 0,
                                            "impression" : 0]){ error in
                                    if error != nil {
                                        storyboardclass.cantalart()
                                        return
                                    }else{
                                        addpostnum(k: k)
                                        if(k==0){
                                            dbhome.setData(["posttext" : self.posttext.text!,
                                                            "date" : Timestamp(date: now),
                                                            "uid" : Auth.auth().currentUser!.uid,
                                                            "movieurl": movieurl,
                                                            "likes": 0,
                                                            "canapp": "canapp",
                                                            "comment" : 0,
                                                            "interested" : [],
                                                            "type" : "post",
                                                            "score" : 0,
                                                            "impression" : 0]){ error in
                                                if error != nil {
                                                    storyboardclass.cantalart()
                                                    return
                                                }else{
                                                    storyboardclass.finish()
                                                    return
                                                }
                                            }
                                        }else{
                                            storyboardclass.finish()
                                            return
                                        }
                                    }
                                }
                            }else{
                                storyboardclass.cantalart()
                                return
                            }
                        }
                    }
                }
            }
        })
    }
    
    
    
    func uploadmovie(k:Int,now:Date,url:URL,completion : ((String?) -> Void)?) {
        let currentTimeStampInSecond = Int64(floor(now.timeIntervalSince1970 * 1000))
        let storage = Storage.storage()
        let reference = storage.reference()
        var downloadURL = "nothing"
        var path = ""
        if(k==0){
            path = "\(String(Auth.auth().currentUser!.uid))/post/\(currentTimeStampInSecond).mp4"
        }else if(k==1){
            path = "\(String(Auth.auth().currentUser!.uid))/compost/\(currentTimeStampInSecond).mp4"
        }
        
        
        let movieRef = reference.child(path)
        var moviedata: Data!
        //            self.newurl = self.compression(beforeurl: self.newurl)
        //圧縮待ち
        do{
            moviedata = try Data(contentsOf: url)
        }catch{
            self.cantalart()
        }
        
            let uploadTask = movieRef.putData(moviedata)
            print("ee")
            print(moviedata)
            uploadTask.observe(.success) { _ in
                print("2")
                print(downloadURL)
                
                movieRef.downloadURL{ url2, error in
                    print("gg")
                    if let url2 = url2 {
                        print("成功")
                        downloadURL = url2.absoluteString
                        completion?(downloadURL)
    //                    do {
    //                        try FileManager.default.removeItem(at: url2)
    //                    } catch {
    //                    }
                        
                        
                    }
                    
                    
                }
            }
            uploadTask.observe(.failure) {
                snapshot in
                
                print("失敗")
                do {
                    try FileManager.default.removeItem(at: url)
                } catch {
                }
                self.cantalart()
                return
            }
    }
    
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    @objc func keyboardhide(){
        self.view.endEditing(true)
    }
    
    func compressVideo(inputURL: URL, completion: @escaping (URL?) -> Void) {
        let outputURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString).appendingPathExtension("mp4")

        let asset = AVAsset(url: inputURL)

        guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetMediumQuality) else {
            completion(inputURL)
            return
        }

        exportSession.outputURL = outputURL
        exportSession.outputFileType = AVFileType.mp4

        exportSession.exportAsynchronously {
            switch exportSession.status {
            case .completed:
                completion(outputURL)
            default:
                completion(inputURL)
            }
        }
    }

    
    
    func compression(beforeurl: URL) -> URL{
        var currentTimeStampInSecond = UInt64()
        Clock.sync(completion:  { now, offset in
            currentTimeStampInSecond = UInt64(floor(now!.timeIntervalSince1970 * 1000))
        })
        
        var documentDirectoryFileURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        //            documentDirectoryFileURL = NSTemporaryDirectory()
        
        
        //②保存するためのパスを作成する
        // 作成するテキストファイルの名前
        let fileName = "\(currentTimeStampInSecond).mov"
        
        
        // ディレクトリのパスにファイル名をつなげてファイルのフルパスを作る
        let path = documentDirectoryFileURL.appendingPathComponent(fileName)
        documentDirectoryFileURL = path
        
        let videoURL: URL = documentDirectoryFileURL
        let mixComposition  = AVMutableComposition()
        
        //アセットの作成
        //動画のアセットとトラックを作成
        let videoAsset: AVURLAsset = AVURLAsset(url: beforeurl, options:nil)
        
        // 元の動画ファイルから、動画（音声なし）トラックの取得
        let videoTrack: AVAssetTrack = (videoAsset.tracks(withMediaType: AVMediaType.video))[0]
        
        // ベースとなる動画のコンポジション作成
        let compositionVideoTrack: AVMutableCompositionTrack! = mixComposition.addMutableTrack(withMediaType: AVMediaType.video, preferredTrackID: kCMPersistentTrackID_Invalid)
        // 動画の長さ設定
        try! compositionVideoTrack.insertTimeRange(CMTimeRangeMake(start: CMTime.zero, duration: videoAsset.duration), of: videoTrack, at: CMTime.zero)
        // 音声付きの動画か判定
        
        if videoAsset.tracks(withMediaType: AVMediaType.audio).count > 0 {
            // 音声付き動画の場合、音声を取得し設定する
            // 元の動画ファイルから、オーディオトラックの取得
            let audioTrack: AVAssetTrack = (videoAsset.tracks(withMediaType: AVMediaType.audio))[0]
            // ベースとなる音声のコンポジション作成
            let compositionAudioTrack: AVMutableCompositionTrack! = mixComposition.addMutableTrack(withMediaType: AVMediaType.audio, preferredTrackID: kCMPersistentTrackID_Invalid)
            // 音声の長さ設定
            try! compositionAudioTrack.insertTimeRange(CMTimeRangeMake(start: CMTime.zero, duration: videoAsset.duration), of: audioTrack, at: CMTime.zero)
        }
        
        // 回転方向の設定
        compositionVideoTrack.preferredTransform = videoTrack.preferredTransform
        // 動画のサイズを取得
        var videoSize: CGSize = videoTrack.naturalSize
        //        videoSize.width = videoSize.width/7
        //        videoSize.height = videoSize.height/7
        // 動画が縦の場合は「true」で、横の場合には「false」が入る
        var isPortrait: Bool = false
        // ビデオを縦横方向
        let transform: CGAffineTransform = videoTrack.preferredTransform
        // 動画が縦かどうかを判定する
        if (transform.a == 0 && transform.d == 0 && (transform.b == 1.0 || transform.b == -1.0) && (transform.c == 1.0 || transform.c == -1.0)) {
            // 動画が縦の場合
            isPortrait = true
            // 「videoSize」に設定している「高さ」と「幅」を反転させる（デフォルトが横向きのサイズの為）
            videoSize = CGSize(width: videoSize.height, height: videoSize.width)
        }
        
        // 合成用コンポジション作成
        let videoComp: AVMutableVideoComposition = AVMutableVideoComposition()
        videoComp.renderSize = videoSize
        // フレームレートの設定
        // TODO: ここの値を調整する事で、動画のフレームレートを落として、容量の削減につながる
        videoComp.frameDuration = CMTimeMake(value: 1, timescale: 30)
        // インストラクションを合成用コンポジションに設定
        let instruction: AVMutableVideoCompositionInstruction = AVMutableVideoCompositionInstruction()
        instruction.timeRange = CMTimeRangeMake(start: CMTime.zero, duration: videoAsset.duration)
        let layerInstruction: AVMutableVideoCompositionLayerInstruction = AVMutableVideoCompositionLayerInstruction.init(assetTrack: compositionVideoTrack)
        instruction.layerInstructions = [layerInstruction]
        videoComp.instructions = [instruction]
        
        if isPortrait {
            
            let FirstAssetScaleFactor: CGAffineTransform = CGAffineTransform(scaleX: 1.0, y: 1.0)
            layerInstruction.setTransform(videoTrack.preferredTransform.concatenating(FirstAssetScaleFactor), at: CMTime.zero)
        }
        
        // 動画のコンポジションをベースにAVAssetExportを生成
        let semaphore = DispatchSemaphore(value: 0)
        let assetExport = AVAssetExportSession(asset: mixComposition, presetName: AVAssetExportPresetHEVCHighestQuality)
        // 合成用コンポジションを設定
        assetExport!.videoComposition = videoComp
        var exportUrl: URL = videoURL
        assetExport!.outputFileType = AVFileType.mp4
        assetExport!.outputURL = exportUrl
        assetExport!.shouldOptimizeForNetworkUse = true
        // エクスポート実行
        assetExport!.exportAsynchronously(completionHandler: { [self]  () -> Void in
            semaphore.signal()
            if assetExport!.status == AVAssetExportSession.Status.failed {
                print("sippai sita you")
                grobalsemaphore.signal()
                //                    exportUrl = beforeurl
                //                    return beforeurl
            }
            if assetExport!.status == AVAssetExportSession.Status.completed {
                print("seikou sita yo")
                grobalsemaphore.signal()
                
                
            }
            
        })
        semaphore.wait()
        print("33333")
        return exportUrl
    }
    
    
    
    
    func picker(_ picker: PHPickerViewController,didFinishPicking results: [PHPickerResult]) {
        print("xxxxxxxxxxxxxxxxxxxxx")
        if results.isEmpty {
            picker.dismiss(animated: false)
            return
        }
        picker.dismiss(animated: true, completion: nil)
        self.images = []
        self.num = 0
        self.removeAllSubviews(parentView: self.postscrollview)
        if(picked == .video){
            seter = .video
            self.CommitBtn.tintColor = .gray
            guard let provider = results.first?.itemProvider else { return }
            guard let typeIdentifier = provider.registeredTypeIdentifiers.first else { return }
            if provider.hasItemConformingToTypeIdentifier(typeIdentifier) {
                provider.loadFileRepresentation(forTypeIdentifier: typeIdentifier) { [self] (url, error) in
                    if let url = url {
                        if let error = error { print("*** error: \(error)") }
                        let fileName = "\(Int(Date().timeIntervalSince1970)).\(url.pathExtension)"
                        let newUrl = URL(fileURLWithPath: NSTemporaryDirectory() + fileName)
                        try? FileManager.default.copyItem(at: url, to: newUrl)
                        self.newurl = newUrl
                        //                        self.newurl = compression(beforeurl: url)
                        //                        grobalsemaphore.wait()
                        self.asset = AVURLAsset(url: self.newurl)
                        //                        self.newurl = (url as! URL)
                        let imageGenerator = AVAssetImageGenerator(asset: (self.asset))
                        imageGenerator.appliesPreferredTrackTransform = true
                        imageGenerator.requestedTimeToleranceAfter = .zero
                        imageGenerator.requestedTimeToleranceBefore = .zero
                        do {
                            let cgimage = try imageGenerator.copyCGImage(at: self.capturingTime, actualTime: nil)
                            self.images.append(UIImage(cgImage: cgimage))
                            self.seter = .video
                            self.addimage()
                        } catch {
                            print(self.asset.duration)
                            print("error desu yo")
                        }
                    }
                    //                    grobalsemaphore.wait()
                }
            }
        }else{
            seter = .image
            self.CommitBtn2.tintColor = .gray
            self.num = 0
            let semaphore = DispatchSemaphore(value: 0)
            // 画像が選択されたらPickerを閉じて、選択した画像を反映
            results.enumerated().forEach { index, result in
                result.itemProvider.loadObject(ofClass: UIImage.self) { item, error in
                    if let error = error {
                        self.num += 1
                        debugPrint(error.localizedDescription)
                    } else if let image = item as? UIImage {
                        self.images.append(image)
                        print("1")
                    }
                    semaphore.signal()
                }
                semaphore.wait()
                print("2")
                if((results.count - self.num) == self.images.count){
                    self.seter = .image
                    addimage()
                    print("3")
                }
            }
        }
    }
    
    
    func addimage(){
        self.removeAllSubviews(parentView: self.postscrollview)
        for index in 0 ..< (self.images.count){
            DispatchQueue.main.async { [self] in
                self.postscrollview.contentSize = CGSize(width: screenWidth*13/15 * CGFloat(index + 1), height: screenHeight/3)
                let imageView = UIImageView(frame: CGRect(x:screenWidth*13/15 * CGFloat(index) + self.imagediff/2, y:self.imagediff/2, width: screenWidth*13/15 - self.imagediff, height: screenHeight/3 - self.imagediff))
                imageView.image = self.images[index]
                imageView.layer.cornerRadius = imageView.frame.size.width * 0.1
                imageView.clipsToBounds = true
                imageView.contentMode = .scaleAspectFit
                imageView.translatesAutoresizingMaskIntoConstraints = false
                imageView.isUserInteractionEnabled = true
                self.postscrollview.addSubview(imageView)
                let cancelview = UIImageView()
                cancelview.image = UIImage(systemName: "multiply.circle.fill")
                cancelview.preferredSymbolConfiguration =
                UIImage.SymbolConfiguration.preferringMulticolor()
                cancelview.frame = CGRect(x:screenWidth*13/15 * CGFloat(index) + imageView.frame.size.width - screenWidth/10, y: screenWidth/25, width: screenWidth/15, height: screenWidth/15)
                cancelview.tintColor = UIColor(.black)
                cancelview.isUserInteractionEnabled = true
                let tap = UITapGestureRecognizer(target: self, action: #selector(self.tapView(_:)))
                tap.delegate = self
                cancelview.tag = index
                tap.numberOfTapsRequired = 1
                cancelview.addGestureRecognizer(tap)
                self.postscrollview.addSubview(cancelview)
                if(seter == .video){
                    let playview = UIImageView()
                    playview.image = UIImage(systemName: "play.circle.fill")
                    playview.frame = CGRect(x: imageView.frame.size.width/2 - screenWidth/20, y: imageView.frame.size.height/2 - screenWidth/20, width: screenWidth/10, height: screenWidth/10)
                    imageView.addSubview(playview)
                    playview.tintColor = UIColor(.white)
                    let tap = UITapGestureRecognizer(target: self, action: #selector(self.govideo))
                    tap.delegate = self
                    tap.numberOfTapsRequired = 1
                    imageView.addGestureRecognizer(tap)
                }
            }
        }
    }
    
    
    
}

extension Postviewcontroller: UITextViewDelegate {
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let existingLines = textView.text.components(separatedBy: .newlines)//既に存在する改行数
        let newLines = text.components(separatedBy: .newlines)//新規改行数
        let linesAfterChange = existingLines.count + newLines.count - 1 //最終改行数。-1は編集したら必ず1改行としてカウントされるから。
        return linesAfterChange <= 25 && textView.text.count + (text.count - range.length) <= maxWordCount
    }
    
    func textViewDidChange(_ textView: UITextView) {
        let existingLines = textView.text.components(separatedBy: .newlines)//既に存在する改行数
        if existingLines.count <= 25 {
            self.wordCountLabel.text = "\(maxWordCount - textView.text.count)"
        }
        
        self.fitssize = self.posttext.sizeThatFits(CGSize(width: screenWidth*13/15, height: screenWidth/2))
        if(self.fitssize.height < screenWidth/2){
            textviewheight = self.posttext.frame.size.height
            self.posttext.frame = CGRect(x:screenWidth/15, y:screenWidth/7, width: screenWidth*13/15, height: self.fitssize.height)
            postscrollview.frame = CGRect(x:screenWidth/15, y:self.fitssize.height + screenWidth/7 , width: screenWidth*13/15, height: screenHeight/3)
        }else{
            self.posttext.frame = CGRect(x:screenWidth/15, y:screenWidth/7, width: screenWidth*13/15, height: screenWidth/2)
            postscrollview.frame = CGRect(x:screenWidth/15, y:screenWidth/2 + screenWidth/7 , width: screenWidth*13/15, height: screenHeight/3)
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







