import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore


class blocklist: UIViewController, UITableViewDataSource {
    


    let subcolor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
    let blocklisttableview = UITableView()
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
    var block : [String:Bool] = [:]
    var documents : [String] = []
    var Userimage : [String : UIImage] = [:]
    var Username : [String : String] = [:]

    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        postdatafromfirebase()
        setupsummaryViewControllertableview()
        title = "ブロックリスト"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        self.view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        
    }
    
    
    @objc  func tapped(_ sender : UITapGestureRecognizer) {
//        searchtext.endEditing(true)
    }
    
    @objc func backhome(_ sender : Any) {
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromLeft
        view.window?.layer.add(transition, forKey: kCATransition)
        self.dismiss(animated: false, completion: nil)
    }
    
    
    func setupsummaryViewControllertableview(){
        blocklisttableview.frame = CGRect(x:0, y: 0, width: screenWidth, height: screenHeight)
        blocklisttableview.dataSource = self
        blocklisttableview.delegate = self
        blocklisttableview.backgroundColor = mainColor
        blocklisttableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        blocklisttableview.contentInset = UIEdgeInsets(top: 0,left: 0, bottom: screenWidth/3,right: 0)
        blocklisttableview.backgroundColor = .clear
        self.view.addSubview(blocklisttableview)
        
    }
    
    
    
    func postdatafromfirebase() {
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid)
            .collection("block").document("block").getDocument { [self] (document, error) in
                if let error = error {
                    print("ドキュメントの取得に失敗しました: \(error.localizedDescription)")
                    return
                }
                
                if let document = document, document.exists {
                    if let block = document.data() as? [String: Bool] {
                        self.block = block
                        self.documents = block.compactMap { $0.value as? Bool == true ? $0.key : nil }
                        self.blocklisttableview.reloadData()
                    } else {
                        print("ドキュメント内にデータがありません")
                    }
                } else {
                    print("ドキュメントが存在しないか取得に失敗しました")
                }
            }
    }

    
    func setuptextelse(cell:UITableViewCell,indexPath:IndexPath){
        let profilename = UILabel()
        let profilebutton = UIButton()
        let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
        personimage.frame = personimageframe
        personimage.center = personimagecenter
        profilebutton.layer.cornerRadius = self.profilebuttonfloat
        profilebutton.clipsToBounds = true
        profilebutton.addSubview(personimage)
        
        
        profilebutton.frame = self.profilebuttonframe
        profilebutton.backgroundColor = profilebuttonbackgroundcolor
        profilebutton.tintColor = profilebuttonbackgroundcolor
        profilebutton.layer.borderColor = profilebuttontintcolor.cgColor
        cell.contentView.addSubview(profilebutton)
        
        profilename.frame = profilenameframe
        profilename.textColor = self.profilenametextColor
        profilename.font = UIFont.boldSystemFont(ofSize: 17)
        cell.contentView.addSubview(profilename)
        
        let uid = self.documents[indexPath.row]
        
        if(self.Userimage.keys.contains(uid)){
            profilebutton.setImage(self.Userimage[uid], for: .normal)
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
                            profilebutton.setImage(image, for: .normal)
                            personimage.removeFromSuperview()
                            
                            self.Userimage = [uid : image]
                        }
                        
                    }
                }
            
        }
        
        if(self.Username.keys.contains(uid)){
            profilename.text = self.Username[uid]
        }else{
            DispatchQueue.global().async{ [self] in
                
                Firestore.firestore().collection("users").document(documents[indexPath.row]).getDocument(){ (data , error) in
                    
                    
                    if error != nil {
                        
                        return
                    }else{
                        profilename.text = (data?.get("name") as! String)
                        
                        self.Username = [uid : data?.get("name") as! String]
                        
                    }
                }
            }
        }
        
    }
    
    func cellheight(indexPath:IndexPath) -> CGFloat{
        
        return screenWidth*0.24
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

extension blocklist: UITableViewDelegate {
    
    // セルがタップされたときの処理を書く
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        let alertController = UIAlertController(title: "情報", message: "ブロックを解除しますか？", preferredStyle: .alert)

        
        let okAction = UIAlertAction(title: "OK", style: .default) { [self] (action) in
            Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("block").document("block").updateData([documents[indexPath.row] : false]){[self] _ in
                let alertController2 = UIAlertController(title: "情報", message: "ブロックが解除されました", preferredStyle: .alert)
                        let okAction2 = UIAlertAction(title: "OK", style: .default) { (action) in
                        }
                        alertController2.addAction(okAction2)
                        present(alertController2, animated: true, completion: nil)
                
            }

        }

        let cancelAction = UIAlertAction(title: "キャンセル", style: .cancel) { (action) in
        }
        
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        present(alertController, animated: true, completion: nil)
        
        return
    }
    
    // スクロールしたときの処理を書く
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
            
        return
    }
}
