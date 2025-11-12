import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore


class setupsummaryViewController: UIViewController, UITableViewDataSource, UIGestureRecognizerDelegate {
    


    let subcolor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
    let summarytableview = UITableView()
    let placeholder = "一覧"
    let personimageframe = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width/8 - 5, height: UIScreen.main.bounds.size.width/8 - 5)
    let personimagecenter = CGPoint(x:UIScreen.main.bounds.size.width/16, y:UIScreen.main.bounds.size.width/16)
    let profilebuttonfloat = CGFloat(UIScreen.main.bounds.size.width/16)
    let profilebuttonframe = CGRect(x: UIScreen.main.bounds.size.width/15, y: UIScreen.main.bounds.size.width/20, width: UIScreen.main.bounds.size.width/8, height: UIScreen.main.bounds.size.width/8)
    let profilebuttonbackgroundcolor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
    let profilebuttontintcolor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.7)
    let profilenametextColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
    let posttexttextColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
    let profilenameframe = CGRect(x: UIScreen.main.bounds.size.width/4, y: UIScreen.main.bounds.size.width/15, width: UIScreen.main.bounds.size.width/1.5, height: 20)
    var cellheight : [Int:CGFloat] = [:]
    var documents : [String] = []
    var Userimage : [String : UIImage] = [:]
    var Username : [String : String] = [:]
    var posttexts : [String:UILabel] =  [:]
    let nofollowtext = UILabel()
    var n = 0
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        postdatafromfirebase()
        setupsummaryViewControllertableview()
        nofollowlabel()
        
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        n += 1
        if(n >= 2){
            documents = []
            postdatafromfirebase()
            setupsummaryViewControllertableview()
            nofollowlabel()
        }
    }
    
    
    @objc  func tapped(_ sender : UITapGestureRecognizer) {
        preUID = self.documents[sender.view!.tag]
        let db = Firestore.firestore()
        let docRef = db.collection("users").document(preUID)

        docRef.getDocument { (document, error) in
          if let document = document, document.exists {
              self.moveprofile(uid:self.documents[sender.view!.tag])
          } else {
          }
        }
    }
    
    
    func nofollowlabel(){
        let statusBarHeight = UIApplication.shared.statusBarFrame.height
        let navigationController: UINavigationController = UINavigationController()
        let navigationBarHeight = navigationController.navigationBar.frame.size.height
            
        nofollowtext.frame = CGRect(x: 0, y: screenHeight/2 - 10 - (screenWidth*0.21 + 10), width: screenWidth, height: 20)
        
        nofollowtext.text = "フォローした人の一覧が表示されます"
        nofollowtext.textColor = .gray
        nofollowtext.isUserInteractionEnabled = false
        nofollowtext.textAlignment = .center
//        nofollowtext.numberOfLines = 0
        summarytableview.addSubview(nofollowtext)
    }
    
    
    func setupsummaryViewControllertableview(){
        let statusBarHeight = UIApplication.shared.statusBarFrame.height
        let navigationController: UINavigationController = UINavigationController()
        let navigationBarHeight = navigationController.navigationBar.frame.size.height
        summarytableview.frame = CGRect(x:0, y: screenWidth*0.21 + 10, width: screenWidth, height: screenHeight)
        summarytableview.dataSource = self
        summarytableview.delegate = self
        summarytableview.backgroundColor = mainColor
        summarytableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        summarytableview.contentInset = UIEdgeInsets(top: 0,left: 0, bottom: screenWidth/3,right: 0)
        summarytableview.backgroundColor = .clear
        self.view.addSubview(summarytableview)
        
    }
    
    
    
    func postdatafromfirebase(){
//        var n = 0
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document("follow").getDocument { [self] (document, error) in
                if let document = document,document.exists,let data = document.data() as? [String:Bool]{
                    let follower = data.filter { $0.value }.map { $0.key }
                    self.documents.append(contentsOf: follower)
                        if(self.documents.count != 0){
                            nofollowtext.isHidden = true
                        }
                        finalgetdata()
                }
            summarytableview.reloadData()
        }
//        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").getDocuments(){ [self] (posts , error) in
//            if error != nil {
//                
//                return
//            }else{
//                guard let posts = posts else{
//                    n += 1
//                    if(n == 2){
//                        finalgetdata()
//                    }
//                    return
//                }
//                let documenttmp = posts.documents
//                for documenttmp0 in documenttmp {
//                    self.documents.append(contentsOf: [documenttmp0.documentID])
//                }
//                n += 1
//                if(n == 2){
//                    if(self.documents.count != 0){
//                        nofollowtext.isHidden = true
//                    }
//                    finalgetdata()
//                }
//            }
//        }
        
    }
    
    func finalgetdata(){
        var n = 0
        documents.forEach { uid in
            Firestore.firestore().collection("users").document(uid).getDocument(){ [self] (data2 , error) in
                
                guard let data2 = data2 else {
                    n = n + 1
                    if(n == documents.count){
                        summarytableview.reloadData()
                    }
                    return
                }
                if error != nil {
                    n = n + 1
                    if(n == documents.count){
                        summarytableview.reloadData()
                    }
                    return
                }else{
                    self.Username[uid] = (data2.get("name") as? String) ?? "No Name"
                    
                    
                    let posttext = UILabel()
                    posttext.text = (data2.get("whatiam") as? String) ?? ""
                    posttext.numberOfLines = 0
                    let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
                    posttext.frame = CGRect(x: screenWidth/4, y: screenWidth/20 + imagesize2/2 - 10 + screenWidth/15, width: rect2.width, height: rect2.height)
                    posttext.numberOfLines = 0
                    posttext.textColor = posttexttextColor
                    self.posttexts[uid] = posttext
                    n = n + 1
                    if(n == documents.count){
                        summarytableview.reloadData()
                    }
                }
            }
            
        }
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
        profilebutton2.isUserInteractionEnabled = true
        profilebutton2.tag = indexPath.row
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.tapped(_:)))
        tap.delegate = self
        tap.numberOfTapsRequired = 1
        profilebutton2.addGestureRecognizer(tap)
        
        profilebutton2.frame = self.profilebuttonframe
        profilebutton2.backgroundColor = profilebuttonbackgroundcolor
        profilebutton2.tintColor = profilebuttonbackgroundcolor
        profilebutton2.layer.borderColor = profilebuttontintcolor.cgColor
        cell.contentView.addSubview(profilebutton2)
        
        profilename2.frame = self.profilenameframe
        profilename2.textColor = self.profilenametextColor
        profilename2.font = UIFont.boldSystemFont(ofSize: 17)
        cell.contentView.addSubview(profilename2)
        
        let uid = self.documents[indexPath.row]
        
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
            if let posttext = posttexts[self.documents[indexPath.row]]{
                cell.contentView.addSubview(posttext)
            }
        }else{
            do{
                DispatchQueue.global().async{ [self] in
                    Firestore.firestore().collection("users").document(documents[indexPath.row]).getDocument(){ (data2 , error) in
                        
                        guard let data2 = data2 else {
                            return
                        }
                        guard let data = data2.data() else{
                            return
                        }
                        if error != nil {
                            
                            return
                        }else{
                            profilename2.text = (data2.get("name") as? String) ?? "No Name"
                            self.Username[uid] = (data2.get("name") as? String) ?? "No Name"
                            
                            
                            let posttext = UILabel()
                            posttext.text = (data2.get("whatiam") as? String) ?? ""
                            posttext.numberOfLines = 0
                            let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
                            posttext.frame = CGRect(x: screenWidth/4, y: screenWidth/20 + imagesize2/2 - 10 + screenWidth/15, width: rect2.width, height: rect2.height)
                            posttext.numberOfLines = 0
                            posttext.textColor = posttexttextColor
                            cell.contentView.addSubview(posttext)
                            self.posttexts[self.documents[indexPath.row]] = posttext
                            
                        }
                    }
                }
            }catch{
                
            }
        }
        
    }
    
    func cellheight(indexPath:IndexPath) -> CGFloat{
    
        
        var posttext = UILabel()
        var rect2: CGSize!
        let uid = documents[indexPath.row]
        if(self.posttexts.keys.contains(uid)){
            posttext = self.posttexts[uid]!
            posttext.numberOfLines = 0
            rect2 = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        }else{
            posttext.text = ""
            rect2 = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        }
        
        return screenWidth*0.24 + (rect2.height)
    }
    
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.documents.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Default", for: indexPath)
        for subview in cell.contentView.subviews{
            subview.removeFromSuperview()
        }
        
        setuptextelse(cell: cell, indexPath: indexPath)
        cell.textLabel?.textColor = self.subcolor
        cell.backgroundColor = .clear
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        var height:CGFloat = 0.0;
        height = cellheight(indexPath:indexPath)
        
        
        return height
        
    }
    


}

extension setupsummaryViewController: UITableViewDelegate {
    
    // セルがタップされたときの処理を書く
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        preUID = self.documents[indexPath.row]
        let db = Firestore.firestore()
        let docRef = db.collection("users").document(preUID)

        docRef.getDocument { (document, error) in
          if let document = document, document.exists {
              self.moveprofile(uid:self.documents[indexPath.row])
          } else {
          }
        }
        
        return
    }
    
    func moveprofile(uid : String) {
        navigationController?.popViewController(animated: true)
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "profileViewController") as! profileViewController
        viewController.uid = uid
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        //        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
        
    }
    
    // スクロールしたときの処理を書く
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
            
        return
    }
}
