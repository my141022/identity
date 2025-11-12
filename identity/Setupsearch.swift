//
//  Setupsearch.swift
//  identity
//
//  Created by 森脇悠太 on 2023/08/13.
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Photos

class Setupsearch: UIViewController, UITableViewDataSource {
    


    let subcolor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
    let searchtext = UITextField()
    var qrcode = UIView()
    let searchtableview = UITableView()
    let placeholder = "検索"
    let personimageframe = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width/8 - 5, height: UIScreen.main.bounds.size.width/8 - 5)
    let personimagecenter = CGPoint(x:UIScreen.main.bounds.size.width/16, y:UIScreen.main.bounds.size.width/16)
    let profilebuttonfloat = CGFloat(UIScreen.main.bounds.size.width/16)
    let profilebuttonframe = CGRect(x: UIScreen.main.bounds.size.width/15, y: UIScreen.main.bounds.size.width/20, width: UIScreen.main.bounds.size.width/8, height: UIScreen.main.bounds.size.width/8)
    let profilebuttonbackgroundcolor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
    let profilebuttontintcolor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.7)
    let profilenametextColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
    let posttexttextColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
    let profilenameframe = CGRect(x: UIScreen.main.bounds.size.width/4, y: UIScreen.main.bounds.size.width/15, width: UIScreen.main.bounds.size.width/1.5, height: 20)
    var cellheight : [CGFloat] = []
    var documents = Array<QueryDocumentSnapshot>()
    var Userimage : [String : UIImage] = [:]
    var Username : [String : String] = [:]
    var posttexts = Array<UILabel>()

    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        
    }
    
    
    func setupsearch(){
        searchtext.frame = CGRect(x:screenWidth*1/15, y: screenWidth*0.21 + 10, width: screenWidth*13/15 - 25, height: screenWidth * 0.1)
        searchtext.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        searchtext.textColor = .white
        searchtext.autocorrectionType = .yes
        searchtext.keyboardType = .default
        searchtext.returnKeyType = .done
        searchtext.autocorrectionType = .no
        searchtext.becomeFirstResponder()
        searchtext.backgroundColor = UIColor(red: 20/255, green: 20/255, blue: 20/255, alpha: 1)
        searchtext.delegate = self
        searchtext.resignFirstResponder()
        searchtext.text = "検索"
        
        qrcode.frame = CGRect(x:screenWidth*14/15 - 15, y: searchtext.frame.origin.y + screenWidth * 0.02, width: screenWidth * 0.07, height: screenWidth * 0.06)
        let QRimage = UIImageView(image: UIImage(systemName: "qrcode"))
        QRimage.frame = CGRect(x: 0, y: 0, width: qrcode.frame.width, height: qrcode.frame.height)
        qrcode.tintColor = .white
        qrcode.addSubview(QRimage)

        
        
        let changeview = UIView(frame: CGRect(x:0, y: 0, width: screenWidth/10, height: screenWidth * 0.05))
        let glass = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        glass.frame = CGRect(x: glass.frame.width/2, y: 0, width: glass.frame.width, height: glass.frame.height)
        changeview.addSubview(glass)
        searchtext.leftView = changeview
        searchtext.leftView?.tintColor = .gray
        searchtext.leftViewMode = .always
        searchtext.textColor = .gray
        searchtext.layer.cornerRadius = 15
        
        
    }
    
    
    @objc  func tapped(_ sender : UITapGestureRecognizer) {
        searchtext.endEditing(true)
        postdatafromfirebase()
    }

    
    
    func setupsearchtableview(){
        searchtableview.frame = CGRect(x:0, y: searchtext.frame.origin.y +  searchtext.frame.height + 10, width: screenWidth , height: screenHeight - (screenWidth*0.21 + 10 + 15 + screenWidth * 0.1))
        searchtableview.dataSource = self
        searchtableview.delegate = self
        searchtableview.backgroundColor = .clear
        searchtableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        searchtableview.contentInset = UIEdgeInsets(top: 0,left: 0, bottom: screenWidth/3,right: 0)
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapped(_:)))
        searchtableview.backgroundView = UIView(frame: CGRect(x: 0, y: 0, width: searchtableview.frame.width, height: searchtableview.frame.height))
        searchtableview.backgroundView!.addGestureRecognizer(tapGesture)
       
        
    }
    
    
    func setString(_ str2: String) -> [String] {
        var str: [String] = [str2]
        let str3 = str2.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "　", with: "")
        let num = str3.count
        if(num >= 3){
            for i in 3...num {
                for j in 0...num - i {
                    let subs = (str3 as NSString).substring(with: NSRange(location: j, length: i))
                    str.append(subs)
                }
            }
        }
        return str
    }
    
    
    
    func postdatafromfirebase(){
        documents = []
        searchtableview.reloadData()
        guard let text = searchtext.text,text != "" else{return}
//        if(searchtext.text! == nil || searchtext.text! == ""){return}
        let arr : [Any] = setString(searchtext.text!)
//        print(arr)
        let num = Int(arr.count/10)
        var any :[Any] = []
        for i in 0..<num+1{
            any = Array(arr[(i*10)..<min((i+1)*10,arr.count)])
            if (any.isEmpty){
                break
            }
//            print(any)
//            print(i)
            Firestore.firestore().collection("users").whereField("match", arrayContainsAny: any).getDocuments(){ [self]  (post , error) in
//                print("arimasita")
                if error != nil {
//                    print("error")
                    return
                }else{
                    documents += post!.documents
                    if num == i{
                        documents = Array(Set(documents))
                        searchtableview.reloadData()
                    }
                }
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
        
        let uid = self.documents[indexPath.row].documentID
        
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
            
            profilename.text = self.documents[indexPath.row].get("name") as? String
            
            self.Username = [uid : self.documents[indexPath.row].get("name") as! String]
            
            
            
            
        }
   
        let posttext = UILabel()
        posttext.text = self.documents[indexPath.row].get("whatiam") as? String
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        posttext.frame = CGRect(x: screenWidth/4, y: screenWidth/20 + imagesize2/2 - 10 + screenWidth/15, width: rect2.width, height: rect2.height)
        posttext.numberOfLines = 0
        //                posttext.backgroundColor = .white
        posttext.textColor = posttexttextColor
        if(self.cellheight.count <= indexPath.row + 1){
            cell.contentView.addSubview(posttext)
            
            self.posttexts.append(posttext)
            
            
        }else{
            cell.contentView.addSubview(posttexts[indexPath.row])
            
            
        }
        
    }
    
    func cellheight(indexPath:IndexPath) -> CGFloat{
    
        
        
        
        let posttext = UILabel()
        posttext.text = documents[indexPath.row].get("whatiam") as? String
        posttext.numberOfLines = 0
        let rect2: CGSize = posttext.sizeThatFits(CGSize(width: screenWidth/1.4, height: CGFloat.greatestFiniteMagnitude))
        
        return screenWidth*0.24 + rect2.height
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


extension Setupsearch: UITextFieldDelegate {
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField.text == placeholder {
            textField.text = ""
            textField.textColor = .white
        }
        return true
    }
    
//    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
//        if textField.text!.isEmpty {
//            textField.textColor = .gray
//            textField.text = placeholder
//        }
//        return true
//    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.endEditing(true)
        postdatafromfirebase()
        return true
    }

    
}

extension Setupsearch: UITableViewDelegate {
    
    // セルがタップされたときの処理を書く
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        preUID = self.documents[indexPath.row].documentID
        let db = Firestore.firestore()
        let docRef = db.collection("users").document(preUID)

        docRef.getDocument { [self] (document, error) in
          if let document = document, document.exists {
              self.moveprofile(uid:self.documents[indexPath.row].documentID)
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
    
//    // スクロールしたときの処理を書く
//    func scrollViewDidScroll(_ scrollView: UIScrollView) {
//        searchtext.endEditing(true)
//        postdatafromfirebase()
//        return
//    }
}



