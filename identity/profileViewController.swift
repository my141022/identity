//
//  profileViewController.swift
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

 
var profileviewcontroller = profileViewController()


private var myTabBar:UITabBar!
private var myTabBar2:UITabBar!

 
class profileViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate,UITabBarDelegate, UIGestureRecognizerDelegate{
    
    
    var uid = ""
    var image0 = UIImage()
    let imagePicker = UIImagePickerController()
    var profilebutton = UIButton()
    let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
    let followtext = UIButton()
    let followertext = UIButton()
    let comnitytext = UIButton()
    let comnitiertext = UIButton()
    let profilename = UILabel()
    let edit = UIButton()
    let share = UIButton()
    let member = UIButton()
    let follow = UIButton()
//    let maintableview = UITableView()
    let mainView = UIView()
    let whatiam = UILabel()
    let posts: QuerySnapshot? = nil
    var postpagecontrols : [Int : UIPageControl] = [:]
    var postpagecontrols2 : [Int : UIPageControl] = [:]
    var postpagecontrols0 : [Int : UIPageControl] = [:]
    var scrollviews : [Int : UIScrollView] = [:]
    var cellheight : [Int : CGFloat] = [:]
    var scrollviews2 : [Int : UIScrollView] = [:]
    var scrollviews0 : [Int : UIScrollView] = [:]
    var cellheight2 : [Int : CGFloat] = [:]
    var cellheight3 : [Int : CGFloat] = [:]
    var cellheight0 : [Int : CGFloat] = [:]
    var scrollviewnum: [Int: Int] = [:]
    var scrollviewnum2: [Int: Int] = [:]
    var scrollviewnum0: [Int: Int] = [:]
    var videonum: [Int: Int] = [:]
    var videonum2: [Int: Int] = [:]
    var profilebuttons : [Int : UIButton] = [:]
    var imageviews : [Int : UIImageView] = [:]
    var profilebuttons2 : [Int : UIButton] = [:]
    var profilebuttons3 : [Int : UIImage] = [:]
    var profilebuttons0 : [Int : UIButton] = [:]
    var imageviews2 = Array<UIImageView>()
    var profilenames : [Int : UILabel] = [:]
    var profilenames2 : [Int : UILabel] = [:]
    var profilenames0 : [Int : UILabel] = [:]
    var profilenames3 : [Int : String] = [:]
    var posttexts  : [Int : UILabel] = [:]
    var posttexts2 : [Int : UILabel] = [:]
    var posttexts3 : [Int : UILabel] = [:]
    var posttexts0 : [Int : UILabel] = [:]
    var rect = CGSize(width: 0, height: 0)
    var rect5 = CGSize(width: 0, height: 0)
    var Posts0: QuerySnapshot!
    var Posts: QuerySnapshot!
    var Posts2: QuerySnapshot!
    var Posts3: QuerySnapshot!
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
//    let memberchat.a3posttext = UITextView()
    
    var asset : [Int:AVURLAsset] = [:]
    var asset2 : [Int:AVURLAsset] = [:]
    //    var asset2 : [AVURLAsset] = []
    var cgImages : [CGImage] = []
    //    var cgImages : [CGImage] = []
    var playerItem : AVPlayerItem!
    var videoPlayer = AVPlayer()
    let capturingTime: CMTime = CMTimeMakeWithSeconds(Float64(0), preferredTimescale: 1)
    var tagcount: Int = 0
    var tagcount2: Int = 0
    var videocount: Int = 0
    var videocount2: Int = 0
    let grobalsemaphore = DispatchSemaphore(value: 0)
    let grobalsemaphore2 = DispatchSemaphore(value: 0)
    var maxWordCount: Int = 150 //最大文字数
    var wordCountLabel = UILabel()
    var textviewheight = screenWidth*0.05
    var fitssize : CGSize!
    let placeholder = "テキストを入力"
//    let memberchat.keyboardview = UIView()
    var isShown = false
    var keyboardPositionY : CGFloat!
    var tap1: UITapGestureRecognizer!
    var preuidname = ""
    var preuidimagepath = ""
    var preuidwhatiam = ""
    var membercoin : [Int] = []
    var preuidimage = UIImage()
    let hideview = UIView()
    let hideviewtext = UILabel()
    var ismember = false
    let sectionView = UIView(frame: CGRect(x: 0, y: 0, width: screenWidth, height: tabbarheight*2))
//    let sectionView2 = UIView(frame: CGRect(x: 0, y: 0, width: screenWidth, height: tabbarheight))
    var scrollBeginingPoint: CGFloat!
    var beginsectionviewpoint: CGFloat!
    var beginsectionviewpoint2: CGFloat!
    var publicview : profilepublic! = nil
    var memberview : profilemember! = nil
    var publicchat : profilechat! = nil
    var memberchat : profilechat! = nil
    var publicvideoview : profilepublicvideo! = nil
    var membervideoview : profilemembervideo! = nil
    var publicworksview : profilepublicworks! = nil
    var memberworksview : profilememberworks! = nil
    var stopsectionviewpoint : CGFloat!
    var ActivityIndicator = UIActivityIndicatorView()
    let contentview = UIView()
    var memberchoise = 1
    var publicbuttonitem : UIBarButtonItem!
    var memberbuttonitem :UIBarButtonItem!
    var isfirst1 = true
    var isfirst2 = true
    var isfirst3 = true
    var isfirst4 = true
    var isfirst5 = true
    var isfirst6 = true
    var isfirst7 = true
    var isfirst8 = true
    var issubscribe = false
    var membertoggle = false
    
    let firstViewController1:UITabBarItem = UITabBarItem(title: "ポスト", image: nil, tag: 1)
    let secondViewController1:UITabBarItem = UITabBarItem(title: "動画", image: nil, tag: 2)
    let thirdViewController1:UITabBarItem = UITabBarItem(title: "作品", image: nil, tag: 3)
    var fourthViewController1:UITabBarItem = UITabBarItem(title: "チャット", image: nil, tag: 4)

    var firstViewController2:UITabBarItem = UITabBarItem(title: "ポスト", image: nil, tag: 1)
    var secondViewController2:UITabBarItem = UITabBarItem(title: "動画", image: nil, tag: 2)
    var thirdViewController2:UITabBarItem = UITabBarItem(title: "作品", image: nil, tag: 3)
    var fourthViewController2:UITabBarItem = UITabBarItem(title: "チャット", image: nil, tag: 4)
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(false, animated: false)
        if(preUID == ""){
            dismiss(animated: false)
            return
        }
        profileviewcontroller = self
        publicview = profilepublic(parentview: self)
        memberview = profilemember(parentview: self)
        publicchat = profilechat(parentview: self,selectedchat:"chat")
        memberchat = profilechat(parentview: self,selectedchat: "comchat")
        publicvideoview = profilepublicvideo(parentview: self)
        membervideoview = profilemembervideo(parentview: self)
        publicworksview = profilepublicworks(parentview: self)
        memberworksview = profilememberworks(parentview: self)
        setupsubviews()
        setuphideview()
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        // NavigationBarの背景色の設定
        appearance.backgroundColor = mainColor
        // NavigationBarのタイトルの文字色の設定
        appearance.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        self.navigationController?.navigationBar.standardAppearance = appearance
        self.navigationController?.navigationBar.scrollEdgeAppearance = appearance
        self.navigationController?.view.addSubview(commonpopdown)
        
        
        // viewDidLoadなどで監視を設定
        
        
        
        view.backgroundColor = mainColor
        fixbackgroundcolor()
        getfromfirebase()
        setupnavigationBar()
        setupprofilename()
        setupwhatiam()
//        memberbutton()
        setupNavigationBar()
        
        
        if(preUID == Auth.auth().currentUser!.uid){
            self.setupedit()
        }
        self.setupprofilebutton()
        
        self.setupmainHeaderView()
        self.setuptabbar()
        self.setuptabbar2()
        checkmember()
//        self.view.addSubview(self.maintableview)
    }
    
    
    func fixbackgroundcolor(){
        let fixbackground = UIView()
        fixbackground.backgroundColor = mainColor
        fixbackground.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        view.addSubview(fixbackground)
    }
    
//    func memberbutton(){
//        publicbuttonitem = UIBarButtonItem(title: "一般", style: .done, target: self, action: #selector(publicButtonPressed))
//        memberbuttonitem = UIBarButtonItem(title: "会員", style: .done, target: self, action: #selector(memberButtonPressed))
//        memberbuttonitem.tintColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.8)
//        let space = UIBarButtonItem(title: "  ", style: .done, target: nil, action: nil)
//        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
//        self.navigationItem.rightBarButtonItems = [space,memberbuttonitem ,space,publicbuttonitem]
//    }
//    
    private func setupNavigationBar() {
        // カスタムビューを作成
        let customView = createToggleView()
        
        // カスタムビューを含むUIBarButtonItemを作成
        let customBarButtonItem = UIBarButtonItem(customView: customView)
        
        // ナビゲーションバーの右側にカスタムバーアイテムを設定
        navigationItem.rightBarButtonItem = customBarButtonItem
    }

    private func createToggleView() -> UIView {
        let toggleView = UIView()
        toggleView.frame = CGRect(x: 0, y: 0, width: 130, height: 30)
        
        let generalButton = UIButton()
        let memberButton = UIButton()
        let highlightView = UIView()

        toggleView.layer.cornerRadius = 15
        toggleView.layer.borderWidth = 1
        toggleView.layer.borderColor = UIColor.white.cgColor
        toggleView.backgroundColor = UIColor(white: 1, alpha: 0.7)
        toggleView.clipsToBounds = true
        highlightView.layer.cornerRadius = 15
        
        let buttonWidth = toggleView.frame.width / 2
        
        highlightView.frame = CGRect(x: 0, y: 0, width: buttonWidth, height: toggleView.frame.height)
        highlightView.backgroundColor = UIColor.white
        toggleView.addSubview(highlightView)
        
        generalButton.frame = CGRect(x: 0, y: 0, width: buttonWidth, height: toggleView.frame.height)
        generalButton.setTitle("一般", for: .normal)
        generalButton.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
        generalButton.setTitleColor(UIColor.black, for: .normal)
        generalButton.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
        toggleView.addSubview(generalButton)
        
        memberButton.frame = CGRect(x: buttonWidth, y: 0, width: buttonWidth, height: toggleView.frame.height)
        memberButton.setTitle("会員", for: .normal)
        memberButton.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
        memberButton.setTitleColor(UIColor.black, for: .normal)
        memberButton.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
        toggleView.addSubview(memberButton)
        
        return toggleView
    }

    @objc private func buttonTapped(_ sender: UIButton) {
        guard let toggleView = sender.superview else { return }
        
        let highlightView = toggleView.subviews.first { $0 is UIView && $0 != sender }!
                
        let buttonWidth = toggleView.frame.width / 2
        membertoggle.toggle()
        if(!membertoggle){
            publicButtonPressed()
        }else{
            memberButtonPressed()
        }
        UIView.animate(withDuration: 0.3) { [self] in
            highlightView.frame.origin.x = !membertoggle ? 0 : buttonWidth
        }
    }

    
    
    func getfromfirebase(){
        Firestore.firestore().collection("users").document(preUID).getDocument(){ [self] (document , error) in
            
            if error != nil {
                return
            }else{
                if let document = document, document.exists,let data = document.data() as? [String:Any]{

                preuidname = data["name"] as! String
                let imageurl = data["imageurl"] as! String
                preuidimagepath = data["profileimagepath"] as! String
                preuidwhatiam = data["whatiam"] as! String
                self.membercoin = data["membercoin"] as! [Int]
                if(preUID != Auth.auth().currentUser!.uid){
                    self.setupsubscribes()
                }
                setupwhatiam()
                self.profilename.text = preuidname
                self.setupfollowtext()
                setupsubviews()
                self.setupmainHeaderView()
                self.setuptabbar()
                    updatepostnum(data: data)
                   
                if imageurl != ""{
                    if let url = URL(string: imageurl) {
                        URLSession.shared.dataTask(with: url) { (data, response, error) in
                            // Error handling...
                            guard let imageData = data else { return }
                            DispatchQueue.main.async { [self] in
                                if let image = UIImage(data: imageData){
                                preuidimage = image 
//                                maintableview.reloadData()
                                    if preuidimagepath != ""{
                                        self.setupfirebaseimage()
                                    }
                                }
                            }
                        }.resume()
                    }
                }
                }else{
                    storyboardclass.alert()
                    self.dismiss(animated: true)
                    return
                }
            }
        }
    }
    
    
    func checkmember(){
        if(preUID == Auth.auth().currentUser?.uid || issubscribe){
            hideview.removeFromSuperview()
            ismember = true
            membershowview()
        }else{
            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(preUID).getDocument { [self] (document, error) in
                if error != nil {
                    return
                }
                if let document = document, document.exists {
                    if let issubscribe = document["subscription"] as? Bool{
                        self.issubscribe = issubscribe
                    }
                    let timestamp = document["date"] as! Timestamp
                    let date = timestamp.dateValue()
                    Clock.sync(completion:  { [self] now, offset in
                        if(date > now!){
                            hideview.removeFromSuperview()
                            ismember = true
                            membershowview()
                        }else{
                            ismember = false
                            hideviewtext.isHidden = false
                            ActivityIndicator.stopAnimating()
                            
                        }
                    })
                } else {
                    ismember = false
                    hideviewtext.isHidden = false
                    ActivityIndicator.stopAnimating()
                }
            }
        }
    }
    
    func setupsubviews(){
        publicview.view.isHidden = false
        publicview.view.isUserInteractionEnabled = true
        publicview.view.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
//        publicview.viewDidLoad()
        self.view.addSubview(publicview.view)
    }
    
    func membershowview(){
        myTabBar.selectedItem = myTabBar.items![0]
        hideview.isHidden = true
        hideview.isUserInteractionEnabled = false
        ActivityIndicator.stopAnimating()
    }
    
    
    
    
    func setuphideview(){

        hideview.isHidden = true
        hideview.isUserInteractionEnabled = false
        hideview.frame = CGRect(x: 0, y: mainView.frame.height + tabbarheight, width: screenWidth, height: screenHeight - mainView.frame.height - tabbarheight)
        hideview.backgroundColor = mainColor
        hideviewtext.frame = CGRect(x: 0, y: hideview.frame.height/2 - screenHeight/80, width: screenWidth, height: screenHeight/40)
        hideviewtext.font = UIFont.systemFont(ofSize: screenWidth/30)
        hideviewtext.textColor = subcolor
        hideviewtext.text = "会員限定"
        hideviewtext.isHidden = true
        hideviewtext.isUserInteractionEnabled = false
        hideviewtext.textAlignment = NSTextAlignment.center
        hideview.addSubview(hideviewtext)
        view.addSubview(hideview)
        
        ActivityIndicator = UIActivityIndicatorView()
        ActivityIndicator.frame = CGRect(x: 0, y: hideview.frame.height/2 - screenHeight/80, width: screenWidth, height: screenHeight/40)
        ActivityIndicator.color = .white
        ActivityIndicator.startAnimating()
        hideview.addSubview(ActivityIndicator)
    }
    
    
    
    
    
    func setupprofilename(){
        self.profilename.frame = CGRect(x: screenWidth/3.3, y: screenWidth/4.7, width: screenWidth/1.7, height: 30)
        self.profilename.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
        //        profilename.numberOfLines = 0
        //        self.profilename.font = UIFont.boldSystemFont(ofSize: 17.0)
        self.profilename.font = self.profilename.font.withSize(0.06*screenWidth)
        //                    self.profilename.backgroundColor = .white
        
        self.mainView.addSubview(self.profilename)
    }
    
    
    
    
    func setupnavigationBar(){
        
        self.navigationController?.navigationBar.barTintColor = mainColor
        self.navigationController?.navigationBar.isTranslucent = false
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
    }
    

    
    
    func setuptabbar(){
        myTabBar = UITabBar()
        myTabBar.frame = CGRect(x:0,y:0,width:screenWidth,height:tabbarheight)
        //
        myTabBar.items = [firstViewController1, secondViewController1,thirdViewController1,fourthViewController1]
        myTabBar.delegate = self
        myTabBar.unselectedItemTintColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        myTabBar.selectedItem = firstViewController1
        myTabBar.backgroundColor = mainColor
        sectionView.backgroundColor = mainColor
        sectionView.addSubview(myTabBar)
        sectionView.bringSubviewToFront(myTabBar)
        sectionView.frame = CGRect(x: 0, y: mainView.frame.height, width: screenWidth, height: tabbarheight)
        view.addSubview(sectionView)
        beginsectionviewpoint = sectionView.frame.origin.y
        
        
        let tabBarFont = UIFont.boldSystemFont(ofSize: 15) // フォントサイズを変更
        let tabBarTextAttributes: [NSAttributedString.Key: Any] = [
            .font: tabBarFont
        ]
        
        UITabBarItem.appearance().setTitleTextAttributes(tabBarTextAttributes, for: .normal)
        UITabBarItem.appearance().titlePositionAdjustment = UIOffset(horizontal: 0, vertical: -20);
        
    }
    
    func setuptabbar2(){
        myTabBar2 = UITabBar()
        myTabBar2.frame = CGRect(x:0,y:0,width:screenWidth,height:tabbarheight)

        //
        myTabBar2.items = [firstViewController2, secondViewController2,thirdViewController2,fourthViewController2]
        myTabBar2.delegate = self
        myTabBar2.unselectedItemTintColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        myTabBar2.selectedItem = firstViewController2
        myTabBar2.backgroundColor = mainColor
        sectionView.addSubview(myTabBar2)
        myTabBar2.isHidden = true
        
        
        let tabBarFont = UIFont.boldSystemFont(ofSize: 15) // フォントサイズを変更
        let tabBarTextAttributes: [NSAttributedString.Key: Any] = [
            .font: tabBarFont
        ]
        
        UITabBarItem.appearance().setTitleTextAttributes(tabBarTextAttributes, for: .normal)
        UITabBarItem.appearance().titlePositionAdjustment = UIOffset(horizontal: 0, vertical: -20);
        
    }
    
    func updatepostnum(data:[String:Any]){
        if let publicpostnum = data["publicpostnum"] as? Int{
            firstViewController1.title = "ポスト(" + String(publicpostnum) + ")"
        }else{
            firstViewController1.title = "ポスト(0)"
        }
        if let publicvideonum = data["publicvideopostnum"] as? Int{
            secondViewController1.title = "動画(" + String(publicvideonum) + ")"
        }else{
            secondViewController1.title = "動画(0)"
        }
        if let publicworksnum = data["publicworkspostnum"] as? Int{
            thirdViewController1.title = "作品(" + String(publicworksnum) + ")"
        }else{
            thirdViewController1.title = "作品(0)"
        }
        if let publicchatnum = data["publicchatnum"] as? Int{
            fourthViewController1.title = "チャット(" + String(publicchatnum) + ")"
        }else{
            fourthViewController1.title = "チャット(0)"
        }
        
        
        if let memberpostnum = data["memberpostnum"] as? Int{
            firstViewController2.title = "ポスト(" + String(memberpostnum) + ")"
        }else{
            firstViewController2.title = "ポスト(0)"
        }
        if let membervideonum = data["membervideopostnum"] as? Int{
            secondViewController2.title = "動画(" + String(membervideonum) + ")"
        }else{
            secondViewController2.title = "動画(0)"
        }
        if let memberworksnum = data["memberworkspostnum"] as? Int{
            thirdViewController2.title = "作品(" + String(memberworksnum) + ")"
        }else{
            thirdViewController2.title = "作品(0)"
        }
        if let memberchatnum = data["memberchatnum"] as? Int{
            fourthViewController2.title = "チャット(" + String(memberchatnum) + ")"
        }else{
            fourthViewController2.title = "チャット(0)"
        }
        
    }
    
    
    
    
    func setupwhatiam(){
        self.whatiam.text = preuidwhatiam
        self.whatiam.numberOfLines = 0
        self.whatiam.textColor = .white
        self.whatiam.font = UIFont.systemFont(ofSize: screenWidth*0.04)
        rect = self.whatiam.sizeThatFits(CGSize(width: screenWidth/1.15, height: CGFloat.greatestFiniteMagnitude))
        // 算出された幅と高さをセット
        self.whatiam.frame = CGRect(x: screenWidth/15, y: screenWidth/2.6, width: rect.width, height: rect.height)
    }
    
    
    
    
    
    func setupedit(){
        let title = "編集"
        let buttonSize = (title as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: screenWidth * 0.04)])
        let buttonWidth = buttonSize.width + 30 // 余白の分を追加
        let buttonHeight = buttonSize.height + 10 // 上下の余白の分を追加

        self.edit.frame = CGRect(x: screenWidth - buttonWidth - 20, y: 30, width: buttonWidth, height: buttonHeight)
        self.edit.setTitle(title, for: .normal)
        self.edit.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        self.edit.setTitleColor(UIColor.white, for: .normal)
        self.edit.addTarget(self, action: #selector(self.goedit(_:)), for: .touchUpInside)
        self.edit.layer.borderColor = UIColor.white.cgColor
        self.edit.backgroundColor = mainColor
        self.edit.layer.borderWidth = 0.2
        self.edit.layer.cornerRadius = 15
        
        share.frame = CGRect(x: screenWidth - (buttonWidth + 20)*2, y: 30, width: buttonWidth, height: buttonHeight)
        share.setTitle("共有", for: .normal)
        share.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        share.setTitleColor(UIColor.white, for: .normal)
        share.backgroundColor = .white
        share.addTarget(self, action: #selector(self.goshare(_:)), for: .touchUpInside)
        share.layer.cornerRadius = 15
        self.share.backgroundColor = mainColor
        self.share.layer.borderColor = UIColor.white.cgColor
        self.share.layer.borderWidth = 0.2
        self.share.layer.cornerRadius = 15


        
    }
    
    
    
    func setupsubscribes(){
        self.member.setTitle("会員情報", for: .normal)
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document("follow").getDocument { [self] (document, error) in
            if let document = document, document.exists {
                if let data = document.data(),let bool = data[preUID] as? Bool,bool{
                    self.follow.setTitle("フォロー中", for: .normal)
                }else{
                    self.follow.setTitle("フォローする", for: .normal)
                }
                
            } else {
                self.follow.setTitle("フォローする", for: .normal)
            }
        }
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(preUID).getDocument { [self] (document, error) in
            if let document = document, document.exists {
                Clock.sync(completion:  { [self] now, offset in
                    if let now0 = now{
                        let timestamp = document["date"] as! Timestamp
                        let date = timestamp.dateValue()
                        if(date > now0){
                            self.member.setTitle("会員登録中", for: .normal)
                        }else{
                            self.member.setTitle("会員になる", for: .normal)
                        }
                    }else{
                        self.alert()
                    }

                })
            } else {
                self.member.setTitle("会員になる", for: .normal)
            }
        }
        let title = "フォローする"
        let buttonSize = (title as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: screenWidth * 0.04)])
        let buttonWidth = buttonSize.width + 30
        let buttonHeight = buttonSize.height + 10
        self.follow.frame = CGRect(x: screenWidth - (buttonWidth + 10)*2, y: 20, width: buttonWidth, height: buttonHeight)
        self.follow.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
        self.follow.setTitleColor(UIColor.white, for: .normal)
        self.follow.layer.cornerRadius = 15
        self.follow.backgroundColor = .white
        self.follow.addTarget(self,action: #selector(self.followcheck(_:)),
                              for: UIControl.Event.touchUpInside)
        self.follow.layer.borderColor = UIColor.white.cgColor
        self.follow.backgroundColor = mainColor
        self.follow.layer.borderWidth = 0.2
        self.follow.layer.cornerRadius = 15
        
        self.member.frame = CGRect(x: screenWidth - 10 - buttonWidth, y: 20, width: buttonWidth, height: buttonHeight)
        self.member.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
        self.member.setTitleColor(UIColor.white, for: .normal)
        self.member.addTarget(self,action: #selector(self.membercheck(_:)),
                              for: UIControl.Event.touchUpInside)
        self.member.layer.cornerRadius = 15
        self.member.backgroundColor = mainColor
        self.member.layer.borderColor = UIColor.white.cgColor
        self.member.layer.borderWidth = 0.2
        self.member.layer.cornerRadius = 15
    }
    
    func setupfollowtext(){
        var followernum = 0
        Firestore.firestore().collection("users").document(preUID).collection("follower").document("follower").getDocument(){ [self] (document , error) in
            if error != nil {
                return
            }else{
                if let document = document,document.exists,let data = document.data() as? [String:Bool]{
                    let follower = data.filter { $0.value }.map { $0.key }
                    followernum = follower.count
                }
                self.followtext.setTitle("\(followernum)" + "フォロワー", for: .normal)
                
            }
        }
        self.followtext.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
        rect5 = (self.followtext.titleLabel?.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: screenWidth/20)))!
        self.followtext.frame = CGRect(x: screenWidth/15, y: screenWidth/2.3 + rect.height, width: screenWidth*13/15, height: screenWidth/50)
        self.followtext.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9), for: .normal)
        self.followtext.contentHorizontalAlignment = .left
        //                followtext.titleLabel?.adjustsFontSizeToFitWidth = true
        //                followtext.backgroundColor = .white
    }
    
    
    
    func setupprofilebutton(){
        self.personimage.frame = CGRect(x: 0, y: 0, width: imagesize - 10, height: imagesize - 10)
        //        profilebutton.setImage(personimage, for: .normal)
        self.personimage.center = CGPoint(x:imagesize/2, y:imagesize/2)
        self.profilebutton.addSubview(self.personimage)
        self.profilebutton.imageView?.contentMode = .center
        self.profilebutton.contentHorizontalAlignment = .fill
        self.profilebutton.contentVerticalAlignment = .fill
        self.profilebutton.frame = CGRect(x: screenWidth/15, y: screenWidth/6, width: imagesize, height: imagesize)
        self.profilebutton.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
        self.profilebutton.tintColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
        self.profilebutton.layer.borderColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.7).cgColor
        self.profilebutton.layer.cornerRadius = CGFloat(imagesize / 2)
        if(preUID == Auth.auth().currentUser?.uid){
            self.profilebutton.addTarget(self,
                                         action: #selector(self.goedit(_:)),
                                         for: UIControl.Event.touchUpInside)
        }
    }
    
    
    func setupfirebaseimage(){
        self.profilebutton.setImage(preuidimage, for: .normal)
        self.profilebutton.imageView?.contentMode = .scaleAspectFit
        self.profilebutton.contentHorizontalAlignment = .fill
        self.profilebutton.contentVerticalAlignment = .fill
        self.profilebutton.layer.cornerRadius = CGFloat(imagesize / 2)
        self.profilebutton.clipsToBounds = true
        self.personimage.removeFromSuperview()
    }
    
    
    func setupmainHeaderView() {
        mainView.frame = CGRect(x: 0,y: 0,width: screenWidth,height: screenWidth/2 + rect.height )
        mainView.addSubview(profilebutton)
        mainView.addSubview(profilebutton)
        mainView.addSubview(followtext)
        mainView.addSubview(edit)
        mainView.addSubview(share)
        mainView.addSubview(follow)
        mainView.addSubview(member)
        mainView.addSubview(whatiam)
        view.addSubview(mainView)
        mainView.backgroundColor = mainColor
//        maintableview.tableHeaderView = mainView
//        maintableview.separatorColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.close(_:)))
        tap.delegate = self
        tap.numberOfTapsRequired = 1
        mainView.addGestureRecognizer(tap)
        

    }
    
    func alert(string1 : String = "データの取得に失敗しました", string2: String = "時間を空けてからもう一度お試し下さい" ){
        let alert = UIAlertController(title: "\(string1)", message: "\(string2)", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) {[self] (action) in
            if(string1 == "データの取得に失敗しました"){
                dismiss(animated: true)
            }else{

            }
        }
        alert.addAction(ok)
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
    
//    @objc func publicButtonPressed() {
//        memberchoise = 1
//        sectionView.bringSubviewToFront(myTabBar)
//        myTabBar2.isHidden = true
//        myTabBar.isHidden = false
//        publicbuttonitem.tintColor = nil
//        memberbuttonitem.tintColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.6)
//        changetable()
//    }
//    
//    @objc func memberButtonPressed() {
//        memberchoise = -1
//        sectionView.bringSubviewToFront(myTabBar2)
//        myTabBar2.isHidden = false
//        myTabBar.isHidden = true
//        publicbuttonitem.tintColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.6)
//        memberbuttonitem.tintColor = nil
//        changetable()
//    }
    
    func publicButtonPressed() {
        memberchoise = 1
        sectionView.bringSubviewToFront(myTabBar)
        myTabBar2.isHidden = true
        myTabBar.isHidden = false
        changetable()
    }
    
    func memberButtonPressed() {
        memberchoise = -1
        sectionView.bringSubviewToFront(myTabBar2)
        myTabBar2.isHidden = false
        myTabBar.isHidden = true
        changetable()
    }
    
    @objc func goedit(_ sender : Any) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "editViewController") as! editViewController
        viewController.uid = self.uid
        let nav = UINavigationController(rootViewController: viewController)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true, completion: nil)
        
    }
    
    @objc func goshare(_ sender : Any) {
        let text = "プロフィールを共有"
//        let itemSource = ShareActivityItemSource(shareText: )
        let items = ["https://identitysmallcommunity.com/app/?uid=" + "\(Auth.auth().currentUser!.uid)"] as [Any]
        let activityViewController = UIActivityViewController(activityItems: items, applicationActivities: nil)
        present(activityViewController, animated: true, completion: nil)
        
    }
    
    @objc func followcheck(_ sender : Any) {
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document("follow").getDocument { [self] (document, error) in
            if let document = document, document.exists,let data = document.data() as? [String:Bool],data[preUID] == true{
                self.followalert()
            } else {
                self.follow.setTitle("フォロー中", for: .normal)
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
    }
    
    
    func followalert() {
        let alert = UIAlertController(title: "アラート", message: "フォローを外しますか？", preferredStyle: .alert)
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
            self.follow.setTitle("フォローする", for: .normal)
            self.removefollow()
        }
        //ここから追加
        let cancel = UIAlertAction(title: "キャンセル", style: .cancel) { (acrion) in
        }
        alert.addAction(cancel)
        //ここまで追加
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    @objc func close(_ sender : Any) {
        self.view.endEditing(true)
        
    }
    
    func removefollow(){
        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document("follow")
        let db2 = Firestore.firestore().collection("users").document(preUID).collection("follower").document("follower")
        db.updateData([preUID:false])
        db2.updateData([Auth.auth().currentUser!.uid:false])

        
    }
    
    
    
    @objc func membercheck(_ sender : Any) {
        let vc = MemberViewController(nibName: nil, bundle: nil)
        vc.preuidname = self.preuidname
        vc.membercoin = self.membercoin
        vc.uid = self.uid
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.preferredCornerRadius = 40.0
            sheet.prefersGrabberVisible = true
        }
        vc.presentationController?.delegate = self
        present(vc, animated: true, completion: nil)
        
        
    }
    
    
    
    
    
    
    
    
    @objc func govideo(_ sender: UITapGestureRecognizer){
        if(checkpost==0){
            self.playerItem = AVPlayerItem(asset: self.asset[sender.view!.tag]!)
        }else{
            self.playerItem = AVPlayerItem(asset: self.asset2[sender.view!.tag]!)
        }
        self.videoPlayer = AVPlayer(playerItem: playerItem)
        let playerView = AVPlayerViewController()
        playerView.player = self.videoPlayer
        self.present(playerView, animated: true)
    }
    
    
//    override func viewWillAppear(_ animated: Bool) {
//        print(publicview.view.frame.origin.y)
////        if preuidimagepath != ""{
////            self.setupfirebaseimage()
////        }
////        getfromfirebase()
////        setupwhatiam()
////        setupprofilename()
////        memberbutton()
//        
//    }
//    

    
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    func changetable(){
        self.view.endEditing(true)
//        publicview.maintableview.setContentOffset(publicview.maintableview.contentOffset, animated: false)
//        memberview.maintableview.setContentOffset(memberview.maintableview.contentOffset, animated: false)
//        memberchat.maintableview.setContentOffset(memberchat.maintableview.contentOffset, animated: false)
//        publicvideoview.maintableview.setContentOffset(publicvideoview.maintableview.contentOffset, animated: false)
//        membervideoview.maintableview.setContentOffset(membervideoview.maintableview.contentOffset, animated: false)
//        publicworksview.maintableview.setContentOffset(publicworksview.maintableview.contentOffset, animated: false)
//        memberworksview.maintableview.setContentOffset(memberworksview.maintableview.contentOffset, animated: false)
        
        
        hideview.isHidden = true
        hideview.isUserInteractionEnabled = false
        publicview.view.isHidden = true
        publicview.view.isUserInteractionEnabled = false
        if(!isfirst2){
            publicvideoview.view.isHidden = true
            publicvideoview.view.isUserInteractionEnabled = false
        }
        if(!isfirst3){
            publicworksview.view.isHidden = true
            publicworksview.view.isUserInteractionEnabled = false
        }
        if(!isfirst4){
            memberview.view.isHidden = true
            memberview.view.isUserInteractionEnabled = false
        }
        if(!isfirst5){
            membervideoview.view.isHidden = true
            membervideoview.view.isUserInteractionEnabled = false
        }
        if(!isfirst6){
            memberworksview.view.isHidden = true
            memberworksview.view.isUserInteractionEnabled = false
        }
        if(!isfirst7){
            memberchat.view.isHidden = true
            memberchat.view.isUserInteractionEnabled = false
            memberchat.a3posttext.isHidden = true
            memberchat.keyboardview.isHidden = true
            memberchat.a3posttext.isUserInteractionEnabled = false
            memberchat.keyboardview.isUserInteractionEnabled = false
        }
        if(!isfirst8){
            publicchat.view.isHidden = true
            publicchat.view.isUserInteractionEnabled = false
            publicchat.a3posttext.isHidden = true
            publicchat.keyboardview.isHidden = true
            publicchat.a3posttext.isUserInteractionEnabled = false
            publicchat.keyboardview.isUserInteractionEnabled = false
        }
        var myTabBar0 = UITabBar()
        if(memberchoise == 1){
            myTabBar0 = myTabBar
        }else{
            myTabBar0 = myTabBar2
        }
        switch myTabBar0.selectedItem!.tag * memberchoise{
        case 1:

            publicview.view.isHidden = false
            publicview.view.isUserInteractionEnabled = true
            view.bringSubviewToFront(publicview.view)
            view.bringSubviewToFront(self.mainView)
            view.bringSubviewToFront(self.sectionView)

            if(sectionView.frame.origin.y > 0){
                publicview.maintableview.contentOffset.y = beginsectionviewpoint - sectionView.frame.origin.y
            }else {
                publicview.maintableview.contentOffset.y = max(publicview.maintableview.contentOffset.y,self.mainView.frame.height)
            }

        case 2:
            if(isfirst2){
//                publicvideoview.viewDidLoad()
                publicvideoview.view.frame = CGRect(x: 0, y: tabbarheight, width: screenWidth, height: screenHeight)
                self.view.addSubview(publicvideoview.view)
                isfirst2 = false
            }
            publicvideoview.view.isHidden = false
            publicvideoview.view.isUserInteractionEnabled = true
            view.bringSubviewToFront(publicvideoview.view)
            view.bringSubviewToFront(self.mainView)
            view.bringSubviewToFront(self.sectionView)
            
            if(sectionView.frame.origin.y > 0){
                publicvideoview.maintableview.contentOffset.y = beginsectionviewpoint - sectionView.frame.origin.y
            }else{
                publicvideoview.maintableview.contentOffset.y = max(publicvideoview.maintableview.contentOffset.y,self.mainView.frame.height)
            }
            
        case 3:
            if(isfirst3){
//                publicworksview.viewDidLoad()
                publicworksview.view.frame = CGRect(x: 0, y: tabbarheight, width: screenWidth, height: screenHeight)
                self.view.addSubview(publicworksview.view)
                isfirst3 = false
            }
            publicworksview.view.isHidden = false
            publicworksview.view.isUserInteractionEnabled = true
            view.bringSubviewToFront(publicworksview.view)
            view.bringSubviewToFront(self.mainView)
            view.bringSubviewToFront(self.sectionView)
            
            if(sectionView.frame.origin.y > 0){
                publicworksview.maintableview.contentOffset.y = beginsectionviewpoint - sectionView.frame.origin.y
            }else{
                publicworksview.maintableview.contentOffset.y = max(publicworksview.maintableview.contentOffset.y,self.mainView.frame.height)
            }
        case 4:
            if(isfirst8){
//                memberchat.viewDidLoad()
                publicchat.view.frame = CGRect(x: 0, y: tabbarheight, width: screenWidth, height: screenHeight)
                self.view.addSubview(publicchat.view)
                isfirst8 = false
            }
            
            publicchat.a3posttext.isHidden = false
            publicchat.keyboardview.isHidden = false
            publicchat.a3posttext.isUserInteractionEnabled = true
            publicchat.keyboardview.isUserInteractionEnabled = true
            publicchat.view.isHidden = false
            publicchat.view.isUserInteractionEnabled = true
            
            
            view.bringSubviewToFront(self.mainView)
            view.bringSubviewToFront(self.sectionView)
            
            if(sectionView.frame.origin.y > 0){
                publicchat.maintableview.contentOffset.y = beginsectionviewpoint - sectionView.frame.origin.y
            }else{
                publicchat.maintableview.contentOffset.y = max(publicchat.maintableview.contentOffset.y,self.mainView.frame.height)
            }
            
        case -1:
            if(isfirst4){
//                memberview.viewDidLoad()
                memberview.view.frame = CGRect(x: 0, y: tabbarheight, width: screenWidth, height: screenHeight)
                self.view.addSubview(memberview.view)
                isfirst4 = false
            }
            if(ismember){
                memberview.view.isHidden = false
                memberview.view.isUserInteractionEnabled = true
                view.bringSubviewToFront(memberview.view)
            }else{
                hideview.isHidden = false
                hideview.isUserInteractionEnabled = true
                view.bringSubviewToFront(hideview)
            }

            view.bringSubviewToFront(self.mainView)
            view.bringSubviewToFront(self.sectionView)
            
            if(sectionView.frame.origin.y > 0){
                memberview.maintableview.contentOffset.y = beginsectionviewpoint - sectionView.frame.origin.y
            }else{
                memberview.maintableview.contentOffset.y = max(memberview.maintableview.contentOffset.y,self.mainView.frame.height)
            }
        case -2:
            if(isfirst5){
//                membervideoview.viewDidLoad()
                membervideoview.view.frame = CGRect(x: 0, y: tabbarheight, width: screenWidth, height: screenHeight)
                self.view.addSubview(membervideoview.view)
                isfirst5 = false
            }
                membervideoview.view.isHidden = false
                membervideoview.view.isUserInteractionEnabled = true
                view.bringSubviewToFront(membervideoview.view)


            view.bringSubviewToFront(self.mainView)
            view.bringSubviewToFront(self.sectionView)
            
            if(sectionView.frame.origin.y > 0){
                membervideoview.maintableview.contentOffset.y = beginsectionviewpoint - sectionView.frame.origin.y
            }else{
                membervideoview.maintableview.contentOffset.y = max(membervideoview.maintableview.contentOffset.y,self.mainView.frame.height)
            }
        case -3:
            if(isfirst6){
//                memberworksview.viewDidLoad()
                memberworksview.view.frame = CGRect(x: 0, y: tabbarheight, width: screenWidth, height: screenHeight)
                self.view.addSubview(memberworksview.view)
                isfirst6 = false
            }
                memberworksview.view.isHidden = false
                memberworksview.view.isUserInteractionEnabled = true
                view.bringSubviewToFront(memberworksview.view)


            view.bringSubviewToFront(self.mainView)
            view.bringSubviewToFront(self.sectionView)
            
            if(sectionView.frame.origin.y > 0){
                memberworksview.maintableview.contentOffset.y = beginsectionviewpoint - sectionView.frame.origin.y
            }else{
                memberworksview.maintableview.contentOffset.y = max(memberworksview.maintableview.contentOffset.y,self.mainView.frame.height)
            }
            
        case -4:
            if(isfirst7){
//                memberchat.viewDidLoad()
                memberchat.view.frame = CGRect(x: 0, y: tabbarheight, width: screenWidth, height: screenHeight)
                self.view.addSubview(memberchat.view)
                isfirst7 = false
            }
            
            if(ismember){
                memberchat.a3posttext.isHidden = false
                memberchat.keyboardview.isHidden = false
                memberchat.a3posttext.isUserInteractionEnabled = true
                memberchat.keyboardview.isUserInteractionEnabled = true
                memberchat.view.isHidden = false
                memberchat.view.isUserInteractionEnabled = true
            }else{
                hideview.isHidden = false
                hideview.isUserInteractionEnabled = true
                view.bringSubviewToFront(hideview)
            }
            
            view.bringSubviewToFront(self.mainView)
            view.bringSubviewToFront(self.sectionView)
            
            if(sectionView.frame.origin.y > 0){
                memberchat.maintableview.contentOffset.y = beginsectionviewpoint - sectionView.frame.origin.y
            }else{
                memberchat.maintableview.contentOffset.y = max(memberchat.maintableview.contentOffset.y,self.mainView.frame.height)
            }
            
        default:
            break
        }
    }
    
    func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        changetable()
    }
//    
//    
//    func resetdata(){
//        Posts0 = nil
//        postpagecontrols = [:]
//        postpagecontrols2 = [:]
//        postpagecontrols0 = [:]
//        scrollviews = [:]
//        cellheight = [:]
//        scrollviews2 = [:]
//        scrollviews0 = [:]
//        cellheight2 = [:]
//        cellheight3 = [:]
//        cellheight0 = [:]
//        scrollviewnum = [:]
//        scrollviewnum2 = [:]
//        scrollviewnum0 = [:]
//        videonum = [:]
//        videonum2 = [:]
//        profilebuttons = [:]
//        imageviews = [:]
//        profilebuttons2 = [:]
//        profilebuttons3 = [:]
//        profilebuttons0 = [:]
//        profilenames = [:]
//        profilenames2 = [:]
//        profilenames0 = [:]
//        profilenames3 = [:]
//        posttexts  = [:]
//        posttexts2 = [:]
//        posttexts3 = [:]
//        posttexts0 = [:]
////        maintableview.reloadData()
//
//    }
    
}
 
extension profileViewController: UITableViewDataSource {
    
    func setuppostscroll(postpagecontrol:UIPageControl,postscrollview:UIScrollView,indexPath: IndexPath,cell:UITableViewCell){
        
        let posttext = UILabel()
        posttext.text = Posts0.documents[indexPath.row].get("posttext") as? String
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        
        postscrollview.frame = CGRect(x:0, y: screenWidth * 0.2 + 20 + rect2.height, width: screenWidth, height: screenWidth*4/3)
        
        
        postscrollview.backgroundColor = mainColor
        postscrollview.contentSize = CGSize(width:screenWidth * CGFloat(Posts0.documents[indexPath.row].data().count - 3), height:screenWidth*4/3)
        postscrollview.delegate = self
        postscrollview.isPagingEnabled = true
        postscrollview.showsHorizontalScrollIndicator = false
        
        postpagecontrol.frame = CGRect(x:0, y: screenWidth*0.2 + screenWidth*4/3 + 20 + rect2.height, width: screenWidth, height: screenWidth/15)
        
        postpagecontrol.isUserInteractionEnabled = false
        postpagecontrol.numberOfPages = Posts0.documents[indexPath.row].data().count - 3
        //                        postscrollview.tag = self.postpagecontrols0.count
        cell.contentView.addSubview(postscrollview)
        cell.contentView.addSubview(postpagecontrol)
    }
    
    func setimage(indexPath:IndexPath,postscrollview:UIScrollView){
        
    for index in 0 ..< (self.Posts0.documents[indexPath.row].data().count - 3){
        DispatchQueue.global().async{ [self] in
                var data = Data()
                do{
                 
                        data = try Data(contentsOf: URL(string: Posts0.documents[indexPath.row].get("imageurl" + String(index)) as! String )!)
                    
                    
                }catch{
                }
                DispatchQueue.main.async{
                    let image = UIImage(data: data)!
                    //                        DispatchQueue.main.sync {
                    let imageView = UIImageView(frame: CGRect(x:screenWidth * CGFloat(index), y: 0, width: screenWidth, height: screenWidth*4/3))
                    imageView.image = image
                    imageView.contentMode = .scaleAspectFit
                    postscrollview.addSubview(imageView)
                }
            }
        }
    }
    
    func cellheight(indexPath:IndexPath) -> CGFloat{
        
        var cellheight0 : [Int:CGFloat] = [:]
        if(self.checkpost == 0){
            cellheight0 = cellheight
            Posts0 = Posts
        }else if(self.checkpost == 1){
            cellheight0 = cellheight2
            Posts0 = Posts2
        }else if(self.checkpost == 2){
            cellheight0 = cellheight3
            Posts0 = Posts3
        }
        
        
        if(cellheight0.count <= indexPath.row + 1){
            let posttext = UILabel()
            posttext.text = Posts0.documents[indexPath.row].get("posttext") as? String
            posttext.numberOfLines = 0
            let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
            if(Posts0.documents[indexPath.row].data().keys.contains("imageurl0")||Posts0.documents[indexPath.row].data().keys.contains("movieurl")){
                if(checkpost == 0){
                    cellheight[indexPath.row] = screenWidth*1.64 + 30 + rect2.height
                }else if(checkpost == 1){
                    cellheight2[indexPath.row] = screenWidth*1.64 + 30 + rect2.height
                }
                return screenWidth*1.64 + 30 + rect2.height
            }else{
                if(checkpost == 0){
                    cellheight[indexPath.row] = screenWidth*0.24 + rect2.height
                }else if(checkpost == 1){
                    cellheight2[indexPath.row] = screenWidth*0.24 + rect2.height
                }else if(checkpost == 2){
                    cellheight3[indexPath.row] = screenWidth*0.24 + rect2.height
                }
                
                return screenWidth*0.24 + rect2.height
            }
        }else{
            return cellheight0[indexPath.row]! ?? 0
        }
    }
    
    
    
    func setuptextelse(cell:UITableViewCell,indexPath:IndexPath){
        //        let uid = Posts0.documents[indexPath.row].get("uid") as! String
        
        //
        
        if(checkpost == 0){
            cellheight0 = cellheight
        }else if(checkpost ==  1){
            cellheight0 = cellheight2
        }else if(checkpost == 2){
            cellheight0 = cellheight3
        }
        
        let profilename2 = UILabel()
        profilename2.frame = profilenameframe
        profilename2.textColor = profilenametextColor
        if(checkpost != 2){
            profilename2.text = preuidname
        }
        profilename2.font = UIFont.boldSystemFont(ofSize: 17)
        cell.contentView.addSubview(profilename2)
        
        let profilebutton2 = UIButton()
        let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
        personimage.frame = self.personimageframe
        personimage.center = self.personimagecenter
        profilebutton2.addSubview(personimage)
        
        if(checkpost != 2 && preuidimagepath != ""){
            profilebutton2.setImage(preuidimage, for: .normal)
            profilebutton2.layer.cornerRadius = profilebuttonfloat
            profilebutton2.clipsToBounds = true
            personimage.removeFromSuperview()
        }
        
        if(checkpost == 2){
            if(self.profilebuttons3.count <= indexPath.row + 1){
                
                let uid = Posts0.documents[indexPath.row].get("uid") as! String
                let imagepath = "images/Optional(\"\(uid)\")/profile.png"
                
                DispatchQueue.global().async {[self] in
                    
                    var image = UIImage()
                    let storage = Storage.storage()
                    let reference = storage.reference(withPath: imagepath)
                    //                                    let islandRef = reference.child()
                    
                    // Download in memory with a maximum allowed size of 1MB (1 * 1024 * 1024 bytes)
                    reference.getData(maxSize: 1 * 1024 * 1024) { data, error in
                        if error != nil {
                            // Uh-oh, an error occurred!
                        } else {
                            DispatchQueue.main.async { [self] in
                                
                                Firestore.firestore().collection("users").document(uid).getDocument(){ (data2 , error) in
                                    
                                    
                                    if error != nil {
                                        
                                        return
                                    }else{
                                        profilename2.text = data2?.get("name") as! String
                                        self.profilenames3[indexPath.row] = (data2?.get("name") as! String)
                                        
                                        if(imagepath != ""){
                                            image = UIImage(data: data!)!
                                            profilebutton2.setImage(image, for: .normal)
                                            profilebutton2.layer.cornerRadius = profilebuttonfloat
                                            profilebutton2.clipsToBounds = true
                                            personimage.removeFromSuperview()
                                            self.profilebuttons3[indexPath.row] = image
                                            
                                        }
                                    }
                                }
                                

                            }
                            
                        }
                    }
                }
                
            }
            
            if(self.profilebuttons3.count > indexPath.row + 1){
                profilename2.text = profilenames3[indexPath.row]
                profilebutton2.setImage(self.profilebuttons3[indexPath.row], for: .normal)
                profilebutton2.layer.cornerRadius = profilebuttonfloat
                profilebutton2.clipsToBounds = true
                personimage.removeFromSuperview()
                personimage.removeFromSuperview()
            }
        }
        
        
        
        
        profilebutton2.frame = self.profilebuttonframe
        profilebutton2.backgroundColor = profilebuttonbackgroundcolor
        profilebutton2.tintColor = profilebuttonbackgroundcolor
        profilebutton2.layer.borderColor = profilebuttontintcolor.cgColor
        profilebutton2.layer.cornerRadius = profilebuttonfloat
        cell.contentView.addSubview(profilebutton2)
        
        
        
        
        let posttext = UILabel()
        posttext.text = Posts0.documents[indexPath.row].get("posttext") as? String
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        posttext.frame = CGRect(x: screenWidth/4, y: screenWidth/20 + imagesize2/2 - 10 + screenWidth/15, width: rect2.width, height: rect2.height)
        posttext.numberOfLines = 0
//        posttext.backgroundColor = .white
        posttext.textColor = posttexttextColor
        if(self.cellheight0.count <= indexPath.row + 1){
            cell.contentView.addSubview(posttext)
            if(checkpost == 0){
                self.posttexts[indexPath.row] = posttext
            }else if(checkpost == 1){
                self.posttexts2[indexPath.row] = posttext
            }else if(checkpost == 2){
                self.posttexts3[indexPath.row] = posttext
            }
            
        }else{
            if(checkpost == 0){
                cell.contentView.addSubview(posttexts[indexPath.row]!)
            }else if(checkpost == 1){
                cell.contentView.addSubview(posttexts2[indexPath.row]!)
            }else if(checkpost == 2){
                cell.contentView.addSubview(posttexts3[indexPath.row]!)
            }
            
        }
        
    }
    
    
    
    // セクションの個数を返す
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    // セクションごとにセルの個数を返す
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 0
//        var check = 0
//        if(checkpost == 0){
//            check = self.Posts.documents.count
//        }else if(checkpost == 1){
//            check =  self.Posts2.documents.count
//        }else if(checkpost == 2){
//            check =  self.Posts3.documents.count
//        }
//        return 1
    }
    
    // セルの中身を返す
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "Default", for: indexPath)
        for subview in cell.contentView.subviews{
            subview.removeFromSuperview()
        }
//
//
        cell.isUserInteractionEnabled = false
        
        return cell
    }
    
    // セルの高さを返す
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        var height:CGFloat = 0.0;
//        height = cellheight(indexPath:indexPath)
        
        
        
        return publicview.maintableview.contentSize.height
        
    }
    
}




 
extension profileViewController: UITableViewDelegate {
    
    // セルがタップされたときの処理を書く
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        self.view.endEditing(true)
        
        return
    }
    
//    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
//        scrollBeginingPoint = profileviewcontroller.maintableview.contentOffset.y
//    }
//
//    // スクロールしたときの処理を書く
//    func scrollViewDidScroll(_ scrollView: UIScrollView) {
//        self.view.bringSubviewToFront(memberchat.keyboardview)
//
//        if(beginsectionviewpoint <= sectionView.frame.origin.y){
//            publicview.maintableview.isScrollEnabled = true
//        }
//
//        if(scrollView.isDecelerating){
//            if(beginsectionviewpoint < sectionView.frame.origin.y){
//                maintableview.isScrollEnabled = false
//            }
//        }
//
//        return
//    }
//
//    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
//        if(beginsectionviewpoint < sectionView.frame.origin.y){
//            maintableview.isScrollEnabled = false
//        }
//    }
//
//    func scrollViewDidScrollToTop(_ scrollView: UIScrollView) {
//        if(beginsectionviewpoint < sectionView.frame.origin.y){
//            maintableview.isScrollEnabled = false
//        }
//    }
    
    //
//    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
//
//        sectionView.backgroundColor = mainColor
//        sectionView.addSubview(myTabBar)
//        sectionView.bringSubviewToFront(myTabBar)
//        beginsectionviewpoint = sectionView.frame.origin.y
//        return sectionView
//    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        // 適当な高さ
        return tabbarheight
    }
    
}

//extension profileViewController: UIScrollViewDelegate {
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




 
extension profileViewController: UITextViewDelegate {
    
//    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
//        let existingLines = textView.text.components(separatedBy: .newlines)//既に存在する改行数
//        let newLines = text.components(separatedBy: .newlines)//新規改行数
//        let linesAfterChange = existingLines.count + newLines.count - 1 //最終改行数。-1は編集したら必ず1改行としてカウントされるから。
//        return linesAfterChange <= 25 && textView.text.count + (text.count - range.length) <= maxWordCount
//    }
//    
//    func textViewDidChange(_ textView: UITextView) {
//        let existingLines = textView.text.components(separatedBy: .newlines)//既に存在する改行数
//        if existingLines.count <= 25 {
//            self.wordCountLabel.text = "\(maxWordCount - textView.text.count)"
//        }
//        self.fitssize = memberchat.a3posttext.sizeThatFits(CGSize(width: screenWidth*11/15, height: screenWidth*0.2))
//        
//        if(self.fitssize.height < screenWidth/3){
//            textviewheight = memberchat.a3posttext.frame.size.height
//            memberchat.a3posttext.frame = CGRect(x:screenWidth/15, y:10, width: screenWidth*11/15, height: self.fitssize.height)
//            memberchat.keyboardview.frame = CGRect(x:0, y:screenHeight*0.8 - self.fitssize.height + screenWidth*0.1, width: screenWidth, height: screenHeight*0.2 + self.fitssize.height - screenWidth*0.1)
//        }else{
//            memberchat.a3posttext.frame = CGRect(x:screenWidth/15, y:10, width: screenWidth*11/15, height: screenWidth/3)
//            memberchat.keyboardview.frame = CGRect(x:0, y:screenHeight*0.8 - screenWidth/3, width: screenWidth, height: screenHeight*0.2 + screenWidth/3)
//        }
//        
//    }
    
    
    
    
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









 
extension profileViewController: UIAdaptivePresentationControllerDelegate {
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        setupsubscribes()
        checkmember()
    }
}
