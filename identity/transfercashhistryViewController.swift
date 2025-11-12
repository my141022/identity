import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore


   
class transfercashhistryViewController: UIViewController {
    
    let settingprofittableview = UITableView()
    let mainview = UIView()
    var profit : Int!
    var info : [String:Any] = [:]
    var documents = Array<QueryDocumentSnapshot>()
    var lastDocumentSnapshot: DocumentSnapshot? = nil
    let batchSize: Int = 10
    var Allquery: Query!
    var isFetchingMoreData = false
    var isAllDataFetched = false

    override func viewDidLoad() {
        super.viewDidLoad()
        getdata()
        title = "振込申請履歴"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        


    }
    
    override func viewWillAppear(_ animated: Bool) {
        settingprofittableview.reloadData()
    }
    
    func getdata(){
        self.Allquery = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("requesthistory")
        self.Allquery.getDocuments(){ (posts , error) in
            guard let posts = posts else{
                
                self.setuptableview()
                self.setupmessage()
                return
            }
            self.documents.append(contentsOf: posts.documents)
            if let lastDocument = posts.documents.last {
                self.lastDocumentSnapshot = lastDocument
            }
            self.setuptableview()
            self.setupmessage()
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
                    settingprofittableview.reloadData()
                    
                }
            } catch {
                print("Error fetching home posts: \(error.localizedDescription)")
            }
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

    
    
    
    func setuptableview(){
        settingprofittableview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        settingprofittableview.dataSource = self
        settingprofittableview.delegate = self
        settingprofittableview.register(UITableViewCell.self, forCellReuseIdentifier: "Default")
        settingprofittableview.backgroundColor = mainColor
        self.view.addSubview(settingprofittableview)
        
        settingprofittableview.tableHeaderView = mainview
        
        
    }
    
    func setupmessage(){
        if(documents == []){
            let messagelabel = UILabel()
            messagelabel.frame = CGRect(x: 0, y: screenHeight/2 - 10, width: screenWidth, height: 20)
            messagelabel.textColor = UIColor.white
            messagelabel.text = "履歴はありません"
            messagelabel.textAlignment = .center
            self.view.addSubview(messagelabel)
        }
    }
    
    func move(){
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "transfercashhistrydetailViewController") as! transfercashhistrydetailViewController
        viewController.profit = self.profit
        viewController.info = self.info
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        self.view.window!.layer.add(transition, forKey: kCATransition)
        self.present(navigationController, animated: false, completion: nil)
    }

}



   
extension transfercashhistryViewController: UITableViewDataSource, UITableViewDelegate {
func numberOfSections(in tableView: UITableView) -> Int {
    return 1
}

func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    return self.documents.count
}

func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: "Default", for: indexPath)
    for subview in cell.contentView.subviews{
        subview.removeFromSuperview()
    }
    cell.backgroundColor = mainColor
    cell.textLabel?.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
    
    let content = UILabel()
    content.text = self.documents[indexPath.row]["status"] as? String
    content.font = UIFont.systemFont(ofSize: 13)
    content.textColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.8)
    content.numberOfLines = 0
    let rect = content.sizeThatFits(CGSize(width: screenWidth/1.5, height: CGFloat.greatestFiniteMagnitude))
    content.frame = CGRect(x: 10, y: 10, width: screenWidth/1.5, height: rect.height)
    cell.contentView.addSubview(content)
    
    let date = UILabel()
    date.frame = CGRect(x: 10, y: 75, width: screenWidth/1.5, height: 20)
    date.font = UIFont.systemFont(ofSize: 13)
    let formatter = DateFormatter()
    formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "yMdkHm", options: 0, locale: Locale(identifier: "ja_JP"))
    let timestamp = self.documents[indexPath.row]["date"] as! Timestamp
    date.textColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.5)
    let date0 = timestamp.dateValue()
    date.text = formatter.string(from: date0)
    cell.contentView.addSubview(date)
    
    let profit = UILabel()
    profit.text = "¥" + "\(self.documents[indexPath.row]["振込申請金額"]!)"
    profit.frame = CGRect(x: screenWidth*3/4, y: 40, width: screenWidth/4 - 25, height: 20)
    profit.textAlignment = .right
    cell.contentView.addSubview(profit)
    
    let detail = UILabel()
    detail.text = "詳しく見る"
    detail.frame = CGRect(x: screenWidth*3/4, y: 75, width: screenWidth/4 - 25, height: 20)
    detail.textAlignment = .right
    detail.font = UIFont.systemFont(ofSize: 13)
    detail.textColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.5)
    cell.contentView.addSubview(detail)

    
    return cell
}
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
            return 100
        }


func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    tableView.deselectRow(at: indexPath as IndexPath, animated: true)
    self.info = self.documents[indexPath.row].data()
    self.move()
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


