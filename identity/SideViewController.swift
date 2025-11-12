//
//  SidemenuViewController.swift


import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import PKHUD

var commonimageurl : String = ""
let mainColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 1)

protocol SideViewControllerDelegate: AnyObject {
    func parentViewControllerForSidemenuViewController(_ sidemenuViewController: SideViewController) -> UIViewController
    func shouldPresentForSidemenuViewController(_ sidemenuViewController: SideViewController) -> Bool
    func sidemenuViewControllerDidRequestShowing(_ sidemenuViewController: SideViewController, contentAvailability: Bool, animated: Bool)
    func sidemenuViewControllerDidRequestHiding(_ sidemenuViewController: SideViewController, animated: Bool)
    func sidemenuViewController(_ sidemenuViewController: SideViewController, didSelectItemAt indexPath: IndexPath)
}



class SideViewController: UIViewController {
    private let contentView = UIView(frame: .zero)
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var screenEdgePanGestureRecognizer: UIScreenEdgePanGestureRecognizer!
    private var panGestureRecognizer: UIPanGestureRecognizer!
    weak var delegate: SideViewControllerDelegate?
    private var beganLocation: CGPoint = .zero
    private var beganState: Bool = false
    let sidemenunames = ["プロフィール","設定","コイン","売上","サブスクリプション申請"]
    let sidemenuimages = ["person","gearshape","c.circle","creditcard","arrowshape.turn.up.forward"]
    let imagesize = screenWidth/8
    let followtext = UIButton()
    let uidtext = UIButton()
//    let followertext = UIButton()
//    let comnitytext = UIButton()
//    let comnitiertext = UIButton()
    let profilename = UILabel()
    let profilebutton = UIButton()
    var selectedcell = 0
    let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
    var ActivityIndicator: UIActivityIndicatorView!
    var rect = CGSize(width: 0, height: 0)
    var rect3 = CGSize(width: 0, height: 0)
    
    var isShown: Bool {
        return self.parent != nil
    }
    private var contentMaxWidth: CGFloat {
        return view.bounds.width * 0.8
    }
    private var contentRatio: CGFloat {
        get {
            return contentView.frame.maxX / contentMaxWidth
        }
        set {
            let ratio = min(max(newValue, 0), 1)
            contentView.frame.origin.x = contentMaxWidth * ratio - contentView.frame.width
            contentView.layer.shadowColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.7 * ratio).cgColor
            contentView.layer.shadowRadius = 3.0
            contentView.layer.shadowOpacity = 0.8
            
            view.backgroundColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 0.3 * ratio)
        }
    }
    
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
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
        
        self.view.backgroundColor = mainColor
        self.setupcontentRect()
        
        
        self.ActivityIndicator = UIActivityIndicatorView()
        self.ActivityIndicator.frame = CGRect(x: screenWidth/2.5 - 25, y: screenHeight/2.5 - 25, width: 50, height: 50)
        self.ActivityIndicator.color = .white
        self.contentView.addSubview(ActivityIndicator)
//        ActivityIndicator.backgroundColor = .red
        
        
        if(commonprofileusername == ""){
            ActivityIndicator.startAnimating()
            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).getDocument(){ (data , error) in
                if error != nil {
                    return
                }else{
                    self.stopanimating()
                    commonprofileusername = data?.get("name") as! String
                    let imageurl = data?.get("imageurl") as! String
                    commonimageurl = imageurl
                    commonprofileimagepath = data?.get("profileimagepath") as! String
                    commonwhatiam = data?.get("whatiam") as! String
                    commonmembercoin = data?.get("membercoin") as! [Int]
                    if imageurl != ""{
                        do {
                            let data = try Data(contentsOf: URL(string: imageurl)!)
                            commonprofileimage = UIImage(data: data)!
    //                        self.setupfirebaseimage()
                        } catch let error {
                            print("Error : \(error.localizedDescription)")
                        }
                    }
                    self.setuptableView()
                    self.setupprofilebutton()
                    self.setupfollowtext()
                    self.setupprofilebutton()
                    self.setuptapgesturerecognizer()
                    self.setupprofilename()
//                    self.setupuidtext()
                    if commonprofileimagepath != ""{
                        self.setupfirebaseimage()
                    }
                }
            }
        }else{
            self.stopanimating()
            self.setuptableView()
            self.setupprofilebutton()
            self.setupfollowtext()
            self.setupprofilebutton()
            self.setuptapgesturerecognizer()
            self.setupprofilename()
//            self.setupuidtext()
            if commonprofileimagepath != ""{
                self.setupfirebaseimage()
            }
        }



        

    }
    
    
    
    func setupfollowtext(){
        var followernum = 0
        self.followtext.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
        rect = (followtext.titleLabel?.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: screenWidth/20)))!
        followtext.frame = CGRect(x: 30, y: screenWidth/3.6 + screenWidth/6, width: rect.width, height: rect.height)
        self.followtext.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9), for: .normal)
        self.followtext.contentHorizontalAlignment = .left
        contentView.addSubview(followtext)
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follower").document("follower").getDocument(){ [self] (document , error) in
            if error != nil {
                return
            }else{
                if let document = document,document.exists,let data = document.data() as? [String:Bool]{
                    let follower = data.filter { $0.value }.map { $0.key }
                    followernum = follower.count
                }
                self.followtext.setTitle("\(followernum)" + "フォロワー", for: .normal)
                rect = (followtext.titleLabel?.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: screenWidth/20)))!
                followtext.frame = CGRect(x: 30, y: screenWidth/3.6 + screenWidth/6, width: rect.width, height: rect.height)
            }
        }
    }
    

    
    
    override func viewWillAppear(_ animated: Bool) {
        self.setupprofilename()
        if commonprofileimagepath != ""{
            self.setupfirebaseimage()
        }
    }
    
    
    func setupfirebaseimage(){
        self.profilebutton.setImage(commonprofileimage, for: .normal)
        self.profilebutton.imageView?.contentMode = .scaleAspectFit
        self.profilebutton.contentHorizontalAlignment = .fill
        self.profilebutton.contentVerticalAlignment = .fill
        self.profilebutton.layer.cornerRadius = CGFloat(self.imagesize / 2)
        self.profilebutton.clipsToBounds = true
        self.personimage.removeFromSuperview()
    }
    
    
    
    
    func setupprofilebutton(){
        self.personimage.frame = CGRect(x: 0, y: 0, width: self.imagesize - 5, height: self.imagesize - 5)
        self.personimage.center = CGPoint(x:self.imagesize/2, y:self.imagesize/2)
        self.profilebutton.addSubview(personimage)
        self.profilebutton.frame = CGRect(x: 15, y: screenWidth/15 + screenWidth/5, width: self.imagesize, height: self.imagesize)
        self.profilebutton.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
        self.profilebutton.tintColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
        self.profilebutton.layer.borderColor = UIColor(red: 1, green: 1, blue: 1, alpha:
                                                    0.7).cgColor
        self.profilebutton.layer.cornerRadius = CGFloat(self.imagesize / 2)
        self.profilebutton.addTarget(self,
                                     action: #selector(self.goNext(_ :)),
                                for: UIControl.Event.touchUpInside)
        self.contentView.addSubview(self.profilebutton)
    }
    
    
    
    func setupprofilename(){
        self.profilename.frame = CGRect(x: screenWidth/4.5, y: screenWidth/10 + screenWidth/5, width: screenWidth/1.8, height: 20)
        self.profilename.text = commonprofileusername
        self.profilename.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
        self.profilename.font = self.profilename.font.withSize(0.05*screenWidth)
        self.contentView.addSubview(self.profilename)
    }
    
    
    

    
    
    
//    func setupfollowertext(){
//        followertext.setTitle("0009フォロワー", for: .normal)
//        followertext.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
//        let rect2: CGSize = (followertext.titleLabel?.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: screenWidth/20)))!
//        followertext.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9), for: .normal)
//        followertext.frame = CGRect(x: rect.width + screenWidth/20 + 10, y: screenWidth/3.7 + screenWidth/5, width: rect2.width, height: rect2.height)
//        followertext.contentHorizontalAlignment = .right
//        contentView.addSubview(followertext)
//    }
    
    
    
//
//    func setupcomnitytext(){
//        comnitytext.setTitle("9999メンバー", for: .normal)
//        comnitytext.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
//        rect3 = (comnitytext.titleLabel?.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: screenWidth/20)))!
//        comnitytext.frame = CGRect(x: screenWidth/20, y: screenWidth/2.8 + screenWidth/5, width: rect3.width, height: rect3.height)
//        comnitytext.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9), for: .normal)
//        comnitytext.contentHorizontalAlignment = .right
//        contentView.addSubview(comnitytext)
//    }
    
//    func setupcomnitiertext(){
//        comnitiertext.setTitle("0009" + "    オーナー", for: .normal)
//        comnitiertext.titleLabel?.font = UIFont.systemFont(ofSize: screenWidth*0.04)
//        let rect4: CGSize = (comnitiertext.titleLabel?.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: screenWidth/20)))!
//        comnitiertext.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9), for: .normal)
//        comnitiertext.frame = CGRect(x: rect3.width + screenWidth/20 + 10, y: screenWidth/2.8 + screenWidth/5, width: rect4.width, height: rect4.height)
//        comnitiertext.contentHorizontalAlignment = .right
//        contentView.addSubview(comnitiertext)
//    }
    
    
    func setupcontentRect(){
        var contentRect = view.bounds
        contentRect.size.width = contentMaxWidth
        contentRect.origin.x = -contentRect.width
        contentView.frame = contentRect
        contentView.backgroundColor = mainColor
        contentView.autoresizingMask = .flexibleHeight
        view.addSubview(contentView)
    }
    
    
    
    
    func setuptableView(){
        tableView.frame = CGRect(x: 0, y: screenWidth/1.8 , width: contentView.bounds.width, height: contentView.bounds.height - screenWidth/2)
        tableView.separatorInset = .zero
        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = mainColor
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        contentView.addSubview(tableView)
        tableView.reloadData()
    }
    
    
    func setuptapgesturerecognizer(){
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped(sender:)))
        tapGestureRecognizer.delegate = self
        view.addGestureRecognizer(tapGestureRecognizer)
    }
    
    
    @objc private func backgroundTapped(sender: UITapGestureRecognizer) {
        hideContentView(animated: true) { (_) in
            self.willMove(toParent: nil)
            self.removeFromParent()
            self.view.removeFromSuperview()
        }
    }
    
    func showContentView(animated: Bool) {
        if animated {
            UIView.animate(withDuration: 0.3) {
                self.contentRatio = 1.0
            }
        } else {
            contentRatio = 1.0
        }
    }
    
    func hideContentView(animated: Bool, completion: ((Bool) -> Swift.Void)?) {
        if animated {
            UIView.animate(withDuration: 0.2, animations: {
                self.contentRatio = 0
            }, completion: { (finished) in
                completion?(finished)
            })
        } else {
            contentRatio = 0
            completion?(true)
        }
    }
    
    func startPanGestureRecognizing() {
        if let parentViewController = self.delegate?.parentViewControllerForSidemenuViewController(self) {
            screenEdgePanGestureRecognizer = UIScreenEdgePanGestureRecognizer(target: self, action: #selector(panGestureRecognizerHandled(panGestureRecognizer:)))
            screenEdgePanGestureRecognizer.edges = [.left]
            screenEdgePanGestureRecognizer.delegate = self
            parentViewController.view.addGestureRecognizer(screenEdgePanGestureRecognizer)
            
            panGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(panGestureRecognizerHandled(panGestureRecognizer:)))
            panGestureRecognizer.delegate = self
            parentViewController.view.addGestureRecognizer(panGestureRecognizer)
        }
    }
    
    func stopanimating() {
            self.ActivityIndicator.stopAnimating()
    }
    
    @objc func goNext(_ sender : Any) {
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "profileViewController") as! profileViewController
        viewController.uid = Auth.auth().currentUser!.uid
        preUID = Auth.auth().currentUser!.uid
        viewController.uid = Auth.auth().currentUser!.uid
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
        
    }
    
    
    func move(nextname : String) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        var viewController = storyBoard.instantiateViewController(withIdentifier: nextname)
        if(nextname == "profileViewController"){
            let vc = storyBoard.instantiateViewController(withIdentifier: "profileViewController") as! profileViewController
            preUID = Auth.auth().currentUser!.uid
            vc.uid = Auth.auth().currentUser!.uid
            viewController = vc
        }
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
        
    }
    
    @objc private func panGestureRecognizerHandled(panGestureRecognizer: UIPanGestureRecognizer) {
        guard let shouldPresent = self.delegate?.shouldPresentForSidemenuViewController(self), shouldPresent else {
            return
        }
        
        let translation = panGestureRecognizer.translation(in: view)
        if translation.x > 0 && contentRatio == 1.0 {
            return
        }
        
        let location = panGestureRecognizer.location(in: view)
        switch panGestureRecognizer.state {
        case .began:
            beganState = isShown
            beganLocation = location
            if translation.x  >= 0 {
                self.delegate?.sidemenuViewControllerDidRequestShowing(self, contentAvailability: false, animated: false)
            }
        case .changed:
            let distance = beganState ? beganLocation.x - location.x : location.x - beganLocation.x
            if distance >= 0 {
                let ratio = distance / (beganState ? beganLocation.x : (view.bounds.width - beganLocation.x))
                let contentRatio = beganState ? 1 - ratio : ratio
                self.contentRatio = contentRatio
            }
            
        case .ended, .cancelled, .failed:
            if contentRatio <= 1.0, contentRatio >= 0 {
                if location.x > beganLocation.x {
                    showContentView(animated: true)
                } else {
                    self.delegate?.sidemenuViewControllerDidRequestHiding(self, animated: true)
                }
            }
            beganLocation = .zero
            beganState = false
        default: break
        }
    }
}


extension SideViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return screenHeight/13
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.sidemenunames.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Default", for: indexPath)
        for subview in cell.contentView.subviews{
            subview.removeFromSuperview()
        }
//        cell.textLabel?.text = self.sidemenunames[indexPath.row]
        cell.backgroundColor = mainColor
//        cell.textLabel?.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        
//        
//        let imageView = UIImageView(image: UIImage(systemName: self.sidemenuimages[indexPath.row]))
//        imageView.contentMode = .scaleAspectFit // 画像の表示モードを設定
//        cell.contentView.addSubview(imageView) // セルに画像ビューを追加
        let button = UIButton()
        button.isEnabled = false
        button.adjustsImageWhenDisabled = false
        button.frame = CGRect(x: 40, y: 0, width: cell.contentView.frame.width, height: cell.contentView.frame.height)
        button.setTitle(self.sidemenunames[indexPath.row], for: .normal)
        if let image = UIImage(systemName: self.sidemenuimages[indexPath.row]) {
            let whiteImage = image.withTintColor(.white, renderingMode: .alwaysOriginal)
            button.setImage(whiteImage, for: .normal)
            button.imageView?.contentMode = .scaleAspectFit
            button.imageView?.frame = CGRect(x: 0, y: 0, width: button.frame.height/1.8, height: button.frame.height/1.8)
            let inset: CGFloat = 10
            button.imageEdgeInsets = UIEdgeInsets(top: 0, left: -inset, bottom: 0, right: inset)
            button.titleEdgeInsets = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: -inset)
        }
        button.setTitleColor(.white, for: .normal)
        button.contentHorizontalAlignment = .left
        cell.contentView.addSubview(button)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        delegate?.sidemenuViewController(self, didSelectItemAt: indexPath)
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        
        selectedcell = indexPath.row
        switch selectedcell{
        case 0:
            move(nextname: "profileViewController" )
        case 1:
            move(nextname: "settingViewController")
        case 2:
            move(nextname: "settingcoinViewController")
        case 3:
            move(nextname: "profitViewController")
        case 4:
            move(nextname: "subscriptionrequest")
        default:
            break
        }
        
    }
}

extension SideViewController: UIGestureRecognizerDelegate {
    internal func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        let location = gestureRecognizer.location(in: tableView)
        if tableView.indexPathForRow(at: location) != nil {
            return false
        }
        return true
    }
    
}










////
////  SideViewController.swift
////  identity
////
////  Created by 森脇悠太 on 2022/08/14.
////
//
//import UIKit
//
//protocol SideViewControllerDelegate: AnyObject{
//    func didSelect(sideitem: SideViewController.MenuOptions)
//}
//
//class SideViewController: UIViewController, UITableViewDelegate, UITableViewDataSource{
//
//    let screenWidth = UIScreen.main.bounds.size.width
//    let screenHeight = UIScreen.main.bounds.size.height
//
//    weak var delegate: SideViewControllerDelegate?
//    let profilebutton = UIButton()
//
//    enum MenuOptions: String, CaseIterable{
//        case profile = "プロフィール"
//        case setting = "設定"
//        case category = "カテゴリー"
//        case buy     = "購入内容"
//        case profit  = "収益"
//
//    var imageName: String{
//        switch self{
//        case .profile :
//            return "person"
//        case .setting :
//            return "gearshape"
//        case .category :
//            return "note.text"
//        case .buy :
//            return "cart"
//        case .profit  :
//            return "dollarsign.circle"
//        }
//    }
//
//    }
//
//    private let tableView: UITableView = {
//        let table = UITableView()
//        table.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
//        return table
//    }()
//
//
//    let mainColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 1)
//    let imagesize = 45
//    let followtext = UIButton()
//    let followertext = UIButton()
//    let comnitytext = UIButton()
//    let comnitiertext = UIButton()
//    let profilename = UILabel()
//
//
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        view.backgroundColor = mainColor
//        view.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width - 102, height: UIScreen.main.bounds.size.height)
//        view.addSubview(tableView)
//        tableView.delegate = self
//        tableView.dataSource = self
//
//        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped(sender:)))
//        tapGestureRecognizer.delegate = self
//        view.addGestureRecognizer(tapGestureRecognizer)
//
//
//        profilebutton.setImage(UIImage(systemName: "person.circle"), for: .normal)
//        profilebutton.imageView?.contentMode = .scaleAspectFit
//        profilebutton.contentHorizontalAlignment = .fill
//        profilebutton.contentVerticalAlignment = .fill
//        profilebutton.frame = CGRect(x: 15, y: 53, width: imagesize, height: imagesize)
////        profilebutton.backgroundColor = .white
//        profilebutton.layer.borderColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.7).cgColor
//        profilebutton.layer.cornerRadius = CGFloat(imagesize / 2)
//        profilebutton.addTarget(self,
//                                action: #selector(goNext(_ :)),
//                        for: UIControl.Event.touchUpInside)
//
//        profilename.frame = CGRect(x: 77, y: 65, width: screenWidth - 200, height: 20)
//        profilename.text = "自分だけのコミュニティーを作ろうfdsklajf"
//        profilename.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
////        profilename.numberOfLines = 0
//        profilename.font = profilename.font.withSize(0.04*screenWidth)
////        profilename.backgroundColor = .white
//
//
//        followtext.frame = CGRect(x: 15, y: 120, width: 120, height: 20)
//        followtext.setTitle("9フォロー", for: .normal)
//        followtext.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1), for: .normal)
//        followtext.contentHorizontalAlignment = .right
////        followtext.backgroundColor = .white
//
//        followertext.frame = CGRect(x: 140, y: 120, width: 140, height: 20)
//        followertext.setTitle("9フォロワー", for: .normal)
//        followertext.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1), for: .normal)
//        followertext.contentHorizontalAlignment = .right
////        followertext.backgroundColor = .white
//
//        comnitytext.frame = CGRect(x: 15, y: 160, width: 120, height: 20)
//        comnitytext.setTitle("9999メンバー", for: .normal)
//        comnitytext.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1), for: .normal)
//        comnitytext.contentHorizontalAlignment = .right
////        comnitytext.backgroundColor = .white
//
//        comnitiertext.frame = CGRect(x: 140, y: 160, width: 140, height: 20)
//        comnitiertext.setTitle("9オーナー", for: .normal)
//        comnitiertext.setTitleColor(UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1), for: .normal)
//        comnitiertext.contentHorizontalAlignment = .right
////        comnitiertext.backgroundColor = .white
//
//        view.addSubview(profilename)
//        view.addSubview(profilebutton)
//        view.addSubview(followtext)
//        view.addSubview(followertext)
//        view.addSubview(comnitytext)
//        view.addSubview(comnitiertext)
//
//    }
//
//    override func viewDidLayoutSubviews() {
//        super.viewDidLayoutSubviews()
//        tableView.frame = CGRect(x: 0,y: view.safeAreaInsets.top + 150, width: view.bounds.size.width, height: view.bounds.size.height)
//        tableView.backgroundColor = mainColor
//    }
//
//
//
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return MenuOptions.allCases.count
//    }
//
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
//        cell.textLabel?.text = MenuOptions.allCases[indexPath.row].rawValue
//        cell.textLabel?.textColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.9)
//        cell.imageView?.image = UIImage(systemName: MenuOptions.allCases[indexPath.row].imageName)
//        cell.imageView?.tintColor = .white
//        cell.backgroundColor = mainColor
//        cell.contentView.backgroundColor = mainColor
//        return cell
//    }
//
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        tableView.deselectRow(at: indexPath, animated: true)
//        let item = MenuOptions.allCases[indexPath.row]
//        delegate?.didSelect(sideitem: item)
//    }
//
//
//    @objc func goNext(_ sender : Any) {
//
//        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//        let viewController = storyBoard.instantiateViewController(withIdentifier: "profileViewController")
//        let navigationController = UINavigationController(rootViewController: viewController)
//        navigationController.modalPresentationStyle = .fullScreen
//        let transition = CATransition()
//        transition.duration = 0.4
//        transition.type = .push
//        transition.subtype = .fromRight
//        view.window!.layer.add(transition, forKey: kCATransition)
//        present(navigationController, animated: false, completion: nil)
//
//    }
//
//}
//

class loadingview : UIView{
    var ActivityIndicator: UIActivityIndicatorView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.setups()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    func setups(){
        self.ActivityIndicator = UIActivityIndicatorView()
        self.ActivityIndicator.frame = CGRect(x: screenWidth/2.5 - 25, y: screenHeight/2.5 - 25, width: 50, height: 50)
        self.ActivityIndicator.color = .white
        self.addSubview(ActivityIndicator)
    }
    
    func startAnimating() {
        self.ActivityIndicator.startAnimating()
    }

    func stopAnimating() {
        self.ActivityIndicator.stopAnimating()
    }
}

