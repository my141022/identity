//
//  categoryViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2022/08/17.
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore


  
class settingcoinViewController: UIViewController {
    
    let settingcointableview = UITableView()
    let mainview = UIView()
//    var cells : [Int : UITableViewCell] = [:]
    var documents = Array<QueryDocumentSnapshot>()
    var lastDocumentSnapshot: DocumentSnapshot? = nil
    let batchSize: Int = 10
    var Allquery: Query!
    var isFetchingMoreData = false
    var isAllDataFetched = false

    override func viewDidLoad() {
        super.viewDidLoad()
        getdata()
        setupmainview()
        title = "コイン"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        


    }
    
    func getdata(){
        self.Allquery = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("history").order(by :"date",descending: true)
        self.Allquery.limit(to: self.batchSize).getDocuments(){ (posts , error) in
            guard let posts = posts else{
                self.setups()
                return
            }
            self.documents.append(contentsOf: posts.documents)
            if let lastDocument = posts.documents.last {
                self.lastDocumentSnapshot = lastDocument
            }
            self.setups()
            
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
                    settingcointableview.reloadData()
                    
                }
            } catch {
                print("Error fetching home posts: \(error.localizedDescription)")
            }
        }
    }
    
    func setups(){
        setuptableview()
        setupmessage()
    }
    
    func setupmessage(){
        if(documents == []){
            let messagelabel = UILabel()
            messagelabel.frame = CGRect(x: 0, y: (screenHeight)/2 - 10 + 100, width: screenWidth, height: 20)
            messagelabel.textColor = UIColor.white
            messagelabel.text = "履歴はありません"
            messagelabel.textAlignment = .center
            self.view.addSubview(messagelabel)
        }
    }
    
    @objc func backhome(_ sender : Any) {
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromLeft
        view.window?.layer.add(transition, forKey: kCATransition)
        self.dismiss(animated: false, completion: nil)
    }
    
    func setupmainview(){
        mainview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: 200)
        let border = CALayer()
        border.frame = CGRect(x: 0, y:mainview.frame.height, width: mainview.frame.width, height: 0.4)
        border.backgroundColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.4).cgColor
        mainview.layer.addSublayer(border)
        let cointext = UILabel()
        cointext.text = "保有coin"
        cointext.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        cointext.textAlignment = .center
        cointext.frame = CGRect(x: screenWidth/4, y: 30, width: screenWidth/4, height: 50)
        let cointext2 = UILabel()
        cointext2.textAlignment = .left
        cointext2.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        cointext2.frame = CGRect(x: screenWidth/2 + 25, y: 30, width: screenWidth/5, height: 50)
        mainview.addSubview(cointext)
        mainview.addSubview(cointext2)
        let coinimage = UIImageView()
        coinimage.frame = CGRect(x: screenWidth/2, y: 45, width: 20, height: 20)
        coinimage.tintColor = .white
        
        let image = UIImage(systemName: "c.circle")
        let config = UIImage.SymbolConfiguration(pointSize: 0.3, weight: UIImage.SymbolWeight(rawValue: 2)!)
        coinimage.image = image
        coinimage.preferredSymbolConfiguration = config
        mainview.addSubview(coinimage)
        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("coin").document("coin")
        db.getDocument { (document, error) in
            if let document = document{
                cointext2.text = "\(document["coin"] ?? "エラー")"
                
            }
        }
        
        let coinbutton = UIButton()
        coinbutton.frame = CGRect(x: 50, y: 100, width: screenWidth - 100, height: 40)
        coinbutton.backgroundColor = UIColor(red: 106/255, green: 110/255, blue: 130/255, alpha: 1)
        coinbutton.addTarget(self,action: #selector(goNext(_:)),
                            for: UIControl.Event.touchUpInside)
        coinbutton.setTitle("コインを購入する", for: .normal)
        coinbutton.contentHorizontalAlignment = .center
        coinbutton.layer.cornerRadius = 20
        mainview.addSubview(coinbutton)
        
        
    }
    
    @objc func goNext(_ sender : Any) {
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "CoinViewController") as! CoinViewController
        preUID = Auth.auth().currentUser!.uid
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        view.window!.layer.add(transition, forKey: kCATransition)
        present(navigationController, animated: false, completion: nil)
        
    }
    
    
    func setuptableview(){
        settingcointableview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        settingcointableview.dataSource = self
        settingcointableview.delegate = self
        settingcointableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        settingcointableview.backgroundColor = mainColor
        self.view.addSubview(settingcointableview)
        
        settingcointableview.tableHeaderView = mainview
        
        
    }

}



  
extension settingcoinViewController: UITableViewDataSource, UITableViewDelegate {
func numberOfSections(in tableView: UITableView) -> Int {
    return 1
}

func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    return self.documents.count
}

func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//    if(cells.count > indexPath.row){
//        return cells[indexPath.row]!
//    }
    let cell = tableView.dequeueReusableCell(withIdentifier: "Default", for: indexPath)
    for subview in cell.contentView.subviews{
        subview.removeFromSuperview()
    }
    print(indexPath.row)
    cell.backgroundColor = mainColor
    cell.textLabel?.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
    
    let content = UILabel()
    if let contenttext = self.documents[indexPath.row]["content"] as? String{
        content.text = contenttext
        content.font = UIFont.systemFont(ofSize: 13)
        content.textColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.8)
        content.numberOfLines = 0
        let rect = content.sizeThatFits(CGSize(width: screenWidth/1.5, height: CGFloat.greatestFiniteMagnitude))
        content.frame = CGRect(x: 10, y: 10, width: screenWidth/1.5, height: rect.height)
        cell.contentView.addSubview(content)
    }
    
    let date = UILabel()
    date.frame = CGRect(x: 10, y: 75, width: screenWidth/1.5, height: 20)
    date.font = UIFont.systemFont(ofSize: 13)
    let formatter = DateFormatter()
    formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "yMdkHm", options: 0, locale: Locale(identifier: "ja_JP"))
    if let timestamp = self.documents[indexPath.row]["date"] as? Timestamp{
        date.textColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.5)
        let date0 = timestamp.dateValue()
        date.text = formatter.string(from: date0)
        cell.contentView.addSubview(date)
    }
    
    let coin = UILabel()
    if let coinnum = self.documents[indexPath.row]["coin"] as? Int {
        coin.text = String(coinnum)
    }
    coin.textColor = UIColor(red: 1, green: 1, blue: 1, alpha: 1)
    coin.frame = CGRect(x: screenWidth*3/4, y: 40, width: screenWidth/4 - 25, height: 20)
    coin.textAlignment = .right
    cell.contentView.addSubview(coin)
//
//    cell.backgroundColor = .clear
//    let cellBackgroundView = UIView()
//    cellBackgroundView.backgroundColor = UIColor.init(red: 1, green: 1, blue: 1, alpha: 0.3)
//    cell.selectedBackgroundView = cellBackgroundView
//    cells[indexPath.row] = cell
    return cell
}
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
            return 100
        }


    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {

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

