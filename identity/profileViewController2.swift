////
////  profileViewController2.swift
////  identity
////
////  Created by 森脇悠太 on 2023/09/03.
////
//
//import UIKit
//import Firebase
//import FirebaseAuth
//import FirebaseFirestore
//import FirebaseStorage
//import SwipeMenuViewController
//
//   
//class profileViewController2: UIViewController, SwipeMenuViewDelegate, SwipeMenuViewDataSource, UITabBarDelegate, UIScrollViewDelegate, UIGestureRecognizerDelegate {
//    
//    var image0 = UIImage()
//    let imagePicker = UIImagePickerController()
//    var profilebutton = UIButton()
//    let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
//    let followtext = UIButton()
//    let followertext = UIButton()
//    let comnitytext = UIButton()
//    let comnitiertext = UIButton()
//    let profilename = UILabel()
//    let edit = UIButton()
//    let member = UIButton()
//    let follow = UIButton()
//    let maintableview = UITableView()
//    let mainView = UIView()
//    let whatiam = UILabel()
//    let posts: QuerySnapshot? = nil
//    var imageviews2 = Array<UIImageView>()
//    var rect = CGSize(width: 0, height: 0)
//    var rect5 = CGSize(width: 0, height: 0)
//    var checkpost = 0;
//    var rect0 = CGSize(width: 0, height: 0)
//    let subcolor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
//    let personimageframe = CGRect(x: 0, y: 0, width: screenWidth/8 - 5, height: screenWidth/8 - 5)
//    let personimagecenter = CGPoint(x:screenWidth/16, y:screenWidth/16)
//    let profilebuttonfloat = CGFloat(screenWidth/16)
//    let profilebuttonframe = CGRect(x: screenWidth/15, y: screenWidth/20, width: screenWidth/8, height: screenWidth/8)
//    let profilebuttonbackgroundcolor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
//    let profilebuttontintcolor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.7)
//    let profilenametextColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
//    let posttexttextColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
//    let profilenameframe = CGRect(x: screenWidth/4, y: screenWidth/15, width: screenWidth/1.5, height: 20)
//    let a3posttext = UITextView()
//    
//
//    var cgImages : [CGImage] = []
//    var tagcount: Int = 0
//    var tagcount2: Int = 0
//    var videocount: Int = 0
//    var videocount2: Int = 0
//    let grobalsemaphore = DispatchSemaphore(value: 0)
//    let grobalsemaphore2 = DispatchSemaphore(value: 0)
//    var maxWordCount: Int = 150 //最大文字数
//    var wordCountLabel = UILabel()
//    var textviewheight = screenWidth*0.05
//    var fitssize : CGSize!
//    let placeholder = "テキストを入力"
//    let keyboardview = UIView()
//    var isShown = false
//    var keyboardPositionY : CGFloat!
//    var tap1: UITapGestureRecognizer!
//    var preuidname = ""
//    var preuidimagepath = ""
//    var preuidwhatiam = ""
//    var preuidimage = UIImage()
//    let hideview = UIView()
//    let hideviewtext = UILabel()
//    var ismember = false
//    let sectionView = UIView(frame: CGRect(x: 0, y: 0, width: screenWidth, height: tabbarheight))
//    var scrollBeginingPoint: CGFloat!
//    var beginsectionviewpoint: CGFloat!
//    var publicview : profilepublic! = nil
//    var myTabBar2:UITabBar!
//    var scrollView = UIScrollView()
//    var swipeMenuView: SwipeMenuView!
//
//        override func viewDidLoad() {
//            super.viewDidLoad()
//            setuptabbar()
//            getfromfirebase()
//            setupnavigationBar()
//            setupprofilename()
//            setupwhatiam()
//            checkmember()
//            
//            
//            
//            if(preUID == Auth.auth().currentUser!.uid){
//                self.setupedit()
//            }else{
//                self.setupsubscribes()
//            }
//            self.setupprofilebutton()
//            self.setupmainHeaderView()
//            self.setupscrollview()
//        }
//
//        // タブの数を返します
//        func numberOfPages(in swipeMenuView: SwipeMenuView) -> Int {
//            return myTabBar2.items!.count
//        }
//
//        // タブのテキストを返します
//        func swipeMenuView(_ swipeMenuView: SwipeMenuView, titleForPageAt index: Int) -> String {
//            return myTabBar2.items![index].title!
//        }
//
//        // タブが選択されたときに表示するViewControllerを返します
//        func swipeMenuView(_ swipeMenuView: SwipeMenuView, viewControllerForPageAt index: Int) -> UIViewController {
//        let viewController = profilepublic()
////            viewController.delegate = self
//            addChild(viewController)
//            return viewController
//        }
//
//        // テーブルをスクロールしたら呼ばれる
//        // テーブルビューのスクロール位置からヘッダーのスクロール位置をセットする
//        func receiveTableViewControllerScroll(_ offset: CGFloat) {
//            let new = mainView.frame.origin.y + 200 + offset - 22
//            let max = mainView.frame.origin.y + 200 + mainView.frame.size.height - 22
//            let now = scrollView.contentOffset.y
//        if new < max {
//                scrollView.setContentOffset(CGPoint(x: 0, y: new), animated: false)
//            } else if now < new {
//                scrollView.setContentOffset(CGPoint(x: 0, y: max), animated: false)
//        }
//        }
//    
//    
//    func setupswipemenu(){
//        // SwipeMenuView
//        swipeMenuView = SwipeMenuView(frame: CGRect(x: 0, y: mainView.frame.height + mainView.frame.origin.y, width: view.frame.width, height: view.frame.height))
//        swipeMenuView.backgroundColor = mainColor
//        swipeMenuView.delegate = self
//        swipeMenuView.dataSource = self
//        scrollView.addSubview(swipeMenuView)
//        var options: SwipeMenuViewOptions = .init()
//        options.tabView.style = .segmented
//    self.swipeMenuView.reloadData(options: options, default: nil, isOrientationChange: false)
//
//    }
//    
//    func setupscrollview(){
//        scrollView.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
//        scrollView.contentSize = CGSize(width: view.frame.width, height: view.frame.height + 100)
//        view.addSubview(scrollView)
//    }
//    
//    func setuptabbar(){
//        myTabBar2 = UITabBar()
//        myTabBar2.frame = CGRect(x:0,y:0,width:screenWidth,height:tabbarheight)
//        let firstViewController:UITabBarItem = UITabBarItem(title: "一般", image: nil, tag: 0)
//        let secondViewController:UITabBarItem = UITabBarItem(title: "会員", image: nil, tag: 1)
//        let thirdViewController:UITabBarItem = UITabBarItem(title: "チャット", image: nil, tag: 2)
//        //
//        myTabBar2.items = [firstViewController, secondViewController,thirdViewController]
//        myTabBar2.delegate = self
//        myTabBar2.unselectedItemTintColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
//        myTabBar2.selectedItem = firstViewController
//        
//        let tabBarFont = UIFont.boldSystemFont(ofSize: 15) // フォントサイズを変更
//        let tabBarTextAttributes: [NSAttributedString.Key: Any] = [
//            .font: tabBarFont
//        ]
//        
//        UITabBarItem.appearance().setTitleTextAttributes(tabBarTextAttributes, for: .normal)
//        UITabBarItem.appearance().titlePositionAdjustment = UIOffset(horizontal: 0, vertical: -20);
//        
//    }
//    
//    
//    func getfromfirebase(){
//        Firestore.firestore().collection("users").document(preUID).getDocument(){ [self] (data , error) in
//            
//            if error != nil {
//                
//                return
//            }else{
//                
//                self.preuidname = data?.get("name") as! String
//                let imageurl = data?.get("imageurl") as! String
//                self.preuidimagepath = data?.get("profileimagepath") as! String
//                self.preuidwhatiam = data?.get("whatiam") as! String
//                setupwhatiam()
//                self.profilename.text = preuidname
//                self.setupfollowtext()
//                self.setupswipemenu()
//                self.setupmainHeaderView()
//                if imageurl != ""{
//                    if let url = URL(string: imageurl) {
//                        URLSession.shared.dataTask(with: url) { (data, response, error) in
//                            // Error handling...
//                            guard let imageData = data else { return }
//                            DispatchQueue.main.async { [self] in
//                                preuidimage = UIImage(data: imageData)!
//                                maintableview.reloadData()
//                                if preuidimagepath != ""{
//                                    self.setupfirebaseimage()
//                                }
//                            }
//                        }.resume()
//                    }
//                }
//            }
//        }
//    }
//    
//    
//    
//    func checkmember(){
//        if(preUID == Auth.auth().currentUser?.uid){
//            ismember = true
//        }else{
//            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(preUID).getDocument { [self] (document, error) in
//                if error != nil {
//                    return
//                }
//                if let document = document, document.exists {
//                    let timestamp = document["date"] as! Timestamp
//                    let date = timestamp.dateValue()
//                    if(date >= Date()){
//                        hideview.removeFromSuperview()
//                        ismember = true
//                    }else{
//                        ismember = false
//                        setuphideview()
//                    }
//                    
//                } else {
//                    ismember = false
//                    setuphideview()
//                }
//            }
//        }
//    }
//    
//    
//    func setuphideview(){
//        hideview.frame = CGRect(x: 0, y: mainView.frame.height + tabbarheight, width: screenWidth, height: screenHeight - mainView.frame.height - tabbarheight)
//        hideview.backgroundColor = mainColor
//        hideviewtext.text = "会員限定"
//        hideviewtext.frame = CGRect(x: 0, y: hideview.frame.height/2 - screenHeight/80, width: screenWidth, height: screenHeight/40)
//        hideviewtext.font = UIFont.systemFont(ofSize: screenWidth/30)
//        hideviewtext.textColor = subcolor
//        hideviewtext.textAlignment = NSTextAlignment.center
//        hideview.addSubview(hideviewtext)
////        maintableview.addSubview(hideview)
//    }
//    
//    
//    
//    func setupprofilename(){
//        self.profilename.frame = CGRect(x: screenWidth/3.3, y: screenWidth/4.7, width: screenWidth/1.7, height: 30)
//        self.profilename.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
//        //        profilename.numberOfLines = 0
//        //        self.profilename.font = UIFont.boldSystemFont(ofSize: 17.0)
//        self.profilename.font = self.profilename.font.withSize(0.06*screenWidth)
//        //                    self.profilename.backgroundColor = .white
//        
//        self.mainView.addSubview(self.profilename)
//    }
//    
//    
//    
//    
//    func setupnavigationBar(){
//        
//        self.navigationController?.navigationBar.barTintColor = mainColor
//        self.navigationController?.navigationBar.isTranslucent = false
//        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
//                                                           style: .done,
//                                                           target: self,
//                                                           action: #selector(backhome))
//    }
//    
//    
//    
//    func setupwhatiam(){
//        self.whatiam.text = preuidwhatiam
//        self.whatiam.numberOfLines = 0
//        self.whatiam.textColor = .white
//        self.whatiam.font = UIFont.systemFont(ofSize: screenWidth*0.04)
//        rect = self.whatiam.sizeThatFits(CGSize(width: screenWidth/1.15, height: CGFloat.greatestFiniteMagnitude))
//        // 算出された幅と高さをセット
//        self.whatiam.frame = CGRect(x: screenWidth/15, y: screenWidth/2.6, width: rect.width, height: rect.height)
//    }
//    
//    
//    
//    
//    
//    func setupedit(){
//        self.edit.frame = CGRect(x: screenWidth/1.25, y: screenWidth/6, width: screenWidth/8.3, height: screenWidth/15)
//        self.edit.setTitle("編集", for: .normal)
//        self.edit.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
//        self.edit.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9), for: .normal)
//        self.edit.addTarget(self,action: #selector(self.gopost(_:)),
//                            for: UIControl.Event.touchUpInside)
//        //        edit.contentHorizontalAlignment = .right
//        //                edit.titleLabel?.adjustsFontSizeToFitWidth = true
//        //                        edit.backgroundColor = .white
//    }
//    
//    
//    
//    func setupsubscribes(){
//        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document(preUID).getDocument { [self] (document, error) in
//            if let document = document, document.exists {
//                
//                self.follow.setTitle("フォロー中", for: .normal)
//            } else {
//                self.follow.setTitle("フォローする", for: .normal)
//            }
//        }
//        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(preUID).getDocument { [self] (document, error) in
//            if let document = document, document.exists {
//                let timestamp = document["date"] as! Timestamp
//                let date = timestamp.dateValue()
//                if(date >= Date()){
//                    self.member.setTitle("会員登録中", for: .normal)
//                }else{
//                    self.member.setTitle("会員になる", for: .normal)
//                }
//                
//            } else {
//                self.member.setTitle("会員になる", for: .normal)
//            }
//        }
//        self.follow.frame = CGRect(x: screenWidth/3, y: 10 + screenWidth/10, width: screenWidth/3, height: screenWidth/15)
//        self.follow.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
//        self.follow.setTitleColor(subcolor, for: .normal)
//        self.follow.addTarget(self,action: #selector(self.followcheck(_:)),
//                              for: UIControl.Event.touchUpInside)
//        //        edit.contentHorizontalAlignment = .right
//        //                edit.titleLabel?.adjustsFontSizeToFitWidth = true
//        //                        edit.backgroundColor = .white
//        
//        self.member.frame = CGRect(x: screenWidth/1.6, y: 10 + screenWidth/10, width: screenWidth/3, height: screenWidth/15)
//        self.member.setTitle("メンバーになる", for: .normal)
//        self.member.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
//        self.member.setTitleColor(subcolor, for: .normal)
//        self.member.addTarget(self,action: #selector(self.membercheck(_:)),
//                              for: UIControl.Event.touchUpInside)
//        //        edit.contentHorizontalAlignment = .right
//        //                edit.titleLabel?.adjustsFontSizeToFitWidth = true
//        //                        edit.backgroundColor = .white
//    }
//    
//    func setupfollowtext(){
//        var followernum = 0
//        Firestore.firestore().collection("users").document(preUID).collection("follower").getDocuments(){ [self] (posts , error) in
//            if error != nil {
//                return
//            }else{
//                if(posts == nil){
//                    print("errerdayoooo")
//                    return
//                }
//                followernum = posts!.count
//                self.followtext.setTitle("\(followernum)" + "フォロワー", for: .normal)
//                
//            }
//        }
//        self.followtext.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
//        rect5 = (self.followtext.titleLabel?.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: screenWidth/20)))!
//        self.followtext.frame = CGRect(x: screenWidth/15, y: screenWidth/2.3 + rect.height, width: screenWidth*13/15, height: screenWidth/50)
//        self.followtext.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9), for: .normal)
//        self.followtext.contentHorizontalAlignment = .left
//        //                followtext.titleLabel?.adjustsFontSizeToFitWidth = true
//        //                followtext.backgroundColor = .white
//    }
//    
//    
//    
//    func setupprofilebutton(){
//        self.personimage.frame = CGRect(x: 0, y: 0, width: imagesize - 10, height: imagesize - 10)
//        //        profilebutton.setImage(personimage, for: .normal)
//        self.personimage.center = CGPoint(x:imagesize/2, y:imagesize/2)
//        self.profilebutton.addSubview(self.personimage)
//        self.profilebutton.imageView?.contentMode = .center
//        self.profilebutton.contentHorizontalAlignment = .fill
//        self.profilebutton.contentVerticalAlignment = .fill
//        self.profilebutton.frame = CGRect(x: screenWidth/15, y: screenWidth/6, width: imagesize, height: imagesize)
//        self.profilebutton.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
//        self.profilebutton.tintColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
//        self.profilebutton.layer.borderColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.7).cgColor
//        self.profilebutton.layer.cornerRadius = CGFloat(imagesize / 2)
//        if(preUID == Auth.auth().currentUser?.uid){
//            self.profilebutton.addTarget(self,
//                                         action: #selector(self.goedit(_:)),
//                                         for: UIControl.Event.touchUpInside)
//        }
//    }
//    
//    
//    func setupfirebaseimage(){
//        self.profilebutton.setImage(preuidimage, for: .normal)
//        self.profilebutton.imageView?.contentMode = .scaleAspectFit
//        self.profilebutton.contentHorizontalAlignment = .fill
//        self.profilebutton.contentVerticalAlignment = .fill
//        self.profilebutton.layer.cornerRadius = CGFloat(imagesize / 2)
//        self.profilebutton.clipsToBounds = true
//        self.personimage.removeFromSuperview()
//    }
//    
//    
//    func setupmainHeaderView() {
//        mainView.frame = CGRect(x: 0,y: 0,width: screenWidth,height: screenWidth/2.2 + rect.height )
//        mainView.addSubview(profilebutton)
//        mainView.addSubview(profilebutton)
//        mainView.addSubview(followtext)
//        mainView.addSubview(followertext)
//        mainView.addSubview(comnitytext)
//        mainView.addSubview(comnitiertext)
//        mainView.addSubview(edit)
//        mainView.addSubview(follow)
//        mainView.addSubview(member)
//        mainView.addSubview(whatiam)
//        mainView.backgroundColor = mainColor
//        scrollView.delegate = self
//        scrollView.addSubview(mainView)
//        let tap = UITapGestureRecognizer(target: self, action: #selector(self.close(_:)))
//        tap.delegate = self
//        tap.numberOfTapsRequired = 1
//        mainView.addGestureRecognizer(tap)
//    }
//    
//    func cantalart(){
//        let alert = UIAlertController(title: "エラー", message: "投稿できませんでした", preferredStyle: .alert)
//        //ここから追加
//        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
//            //            self.dismiss(animated: true, completion: nil)
//        }
//        alert.addAction(ok)
//        //ここまで追加
//        present(alert, animated: true, completion: nil)
//    }
//    
//    
//    @objc func backhome(_ sender : Any) {
//        let transition = CATransition()
//        transition.duration = 0.4
//        transition.type = .push
//        transition.subtype = .fromLeft
//        view.window?.layer.add(transition, forKey: kCATransition)
//        self.dismiss(animated: false, completion: nil)
//    }
//    
//    @objc func goedit(_ sender : Any) {
//        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//        let viewController = storyBoard.instantiateViewController(withIdentifier: "editViewController")
//        let nav = UINavigationController(rootViewController: viewController)
//        nav.modalPresentationStyle = .fullScreen
//        present(nav, animated: true, completion: nil)
//        
//    }
//    
//    @objc func gopost(_ sender : Any) {
//        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//        let viewController = storyBoard.instantiateViewController(withIdentifier: "Postviewcontroller")
//        let nav = UINavigationController(rootViewController: viewController)
//        nav.modalPresentationStyle = .fullScreen
//        present(nav, animated: true, completion: nil)
//        
//    }
//    
//    @objc func followcheck(_ sender : Any) {
//        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document(preUID).getDocument { [self] (document, error) in
//            if let document = document, document.exists {
//                
//                self.followalert()
//            } else {
//                self.follow.setTitle("フォロー中", for: .normal)
//                let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document(preUID)
//                db.setData([preUID : preUID]){ error2 in
//                    if error2 != nil {
//                        self.cantalart()
//                        return
//                    }
//                }
//                let db2 = Firestore.firestore().collection("users").document(preUID).collection("follower").document(Auth.auth().currentUser!.uid)
//                db2.setData([Auth.auth().currentUser!.uid :Auth.auth().currentUser!.uid]){ error3 in
//                    if error3 != nil {
//                        self.cantalart()
//                        return
//                    }
//                }
//            }
//        }
//        
//    }
//    
//    
//    func followalert() {
//        let alert = UIAlertController(title: "アラート", message: "フォローを外しますか？", preferredStyle: .alert)
//        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
//            self.follow.setTitle("フォローする", for: .normal)
//            self.removefollow()
//        }
//        //ここから追加
//        let cancel = UIAlertAction(title: "キャンセル", style: .cancel) { (acrion) in
//        }
//        alert.addAction(cancel)
//        //ここまで追加
//        alert.addAction(ok)
//        present(alert, animated: true, completion: nil)
//    }
//    
//    @objc func close(_ sender : Any) {
//        self.view.endEditing(true)
//        
//    }
//    
//    func removefollow(){
//        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document(preUID).delete()
//        Firestore.firestore().collection("users").document(preUID).collection("follower").document(Auth.auth().currentUser!.uid).delete()
//    }
//    
//    
//    
//    @objc func membercheck(_ sender : Any) {
//        let vc = MemberViewController(nibName: nil, bundle: nil)
//        vc.preuidname = self.preuidname
//        if let sheet = vc.sheetPresentationController {
//            sheet.detents = [.medium(), .large()]
//            sheet.preferredCornerRadius = 40.0
//            sheet.prefersGrabberVisible = true
//        }
//        vc.presentationController?.delegate = self
//        present(vc, animated: true, completion: nil)
//        
//        
//    }
//    
//    
//    func memberalert() {
//        let alert = UIAlertController(title: "アラート", message: "会員をやめますか？", preferredStyle: .alert)
//        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
//            self.member.setTitle("会員になる", for: .normal)
//            self.removemember()
//        }
//        //ここから追加
//        let cancel = UIAlertAction(title: "キャンセル", style: .cancel) { (acrion) in
//        }
//        alert.addAction(cancel)
//        //ここまで追加
//        alert.addAction(ok)
//        present(alert, animated: true, completion: nil)
//    }
//    
//    func removemember(){
//        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(preUID).delete()
//        Firestore.firestore().collection("users").document(preUID).collection("member").document(Auth.auth().currentUser!.uid).delete()
//    }
//    
// 
//
//
//}
//
//
//   
//extension profileViewController2: UIAdaptivePresentationControllerDelegate {
//    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
//        setupsubscribes()
//    }
//}
