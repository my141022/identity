import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Kronos

class transfercashhistrydetailViewController: UIViewController {
    
    var profit : Int!
    var info : [String:Any] = [:]
    let scrollview = UIScrollView()
    var firstheight : CGFloat!
    var ActivityIndicator = UIActivityIndicatorView()
    let contentview = UIView()
    let cancelbutton = UIButton()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "振込申請の詳細履歴"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        let statusBarHeight = view.window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
        let navigationController: UINavigationController = UINavigationController()
        let navigationBarHeight = navigationController.navigationBar.frame.size.height
        firstheight = navigationBarHeight +  statusBarHeight
        setupscroll()
        setupcells()
        details()
        setupload()
        if let status = info["status"] as? String,status == "申請中"{
            setcancelbutton()
        }
    }
    
    func setupcells(){
        let cell2 = CellView(name: "振込申請金額",name2: "\(info["振込申請金額"]!)",select : 4,framey : firstheight + 50,parent : self)
        let cell3 = CellView(name: "手数料",name2: "200",select : 4,framey : firstheight + 50*2 ,parent : self)
        let cell4 = CellView(name: "振込金額",name2: "\(info["振込金額"]!)",select : 4, framey : firstheight + 50*3 ,parent : self)
        let cell5 = CellView(name: "銀行",name2: info["銀行"] as! String,select : 4, framey : firstheight + 50*3 + 90,parent : self)
        let cell6 = CellView(name: "口座種別",name2: info["口座種別"] as! String,select : 4, framey : firstheight + 50*4 + 90,parent : self)
        let cell7 = CellView(name: "支店コード",name2: info["支店コード"] as! String,select : 4, framey : firstheight + 50*5 + 90 ,parent : self)
        let cell8 = CellView(name: "口座番号",name2: info["口座番号"] as! String,select : 4, framey : firstheight + 50*6 + 90 ,parent : self)
        let cell9 = CellView(name: "口座名義(セイ)",name2: info["口座名義(セイ)"] as! String,select : 4, framey : firstheight + 50*7 + 90 ,parent : self)
        let cell10 = CellView(name: "口座名義(メイ)",name2: info["口座名義(メイ)"] as! String,select : 4, framey : firstheight + 50*8 + 90 ,parent : self)
        scrollview.addSubview(cell2)
        scrollview.addSubview(cell3)
        scrollview.addSubview(cell4)
        scrollview.addSubview(cell5)
        scrollview.addSubview(cell6)
        scrollview.addSubview(cell7)
        scrollview.addSubview(cell8)
        scrollview.addSubview(cell9)
        scrollview.addSubview(cell10)
        
        
        let lineLayer = CAShapeLayer()
        let linePath = UIBezierPath()
        linePath.move(to: CGPoint(x: 0, y: firstheight + 50*4)) // 始点
        linePath.addLine(to: CGPoint(x: screenWidth, y: firstheight + 50*4)) // 終点
        lineLayer.path = linePath.cgPath
        lineLayer.strokeColor = UIColor(red: 255/255, green: 200/255, blue: 200/255, alpha: 1).cgColor // 線の色
        lineLayer.lineWidth = 0.1 // 線の幅
        scrollview.layer.addSublayer(lineLayer)
        
        let lineLayer2 = CAShapeLayer()
        let linePath2 = UIBezierPath()
        linePath2.move(to: CGPoint(x: 0, y: firstheight + 50*9 + 90)) // 始点
        linePath2.addLine(to: CGPoint(x: screenWidth, y: firstheight + 50*9 + 90)) // 終点
        lineLayer2.path = linePath2.cgPath
        lineLayer2.strokeColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1).cgColor // 線の色
        lineLayer2.lineWidth = 0.1 // 線の幅
        scrollview.layer.addSublayer(lineLayer2)
        
    }
    
    func details(){
        let detail = UILabel()
        detail.text = "振込内容"
        detail.frame = CGRect(x: 30, y: firstheight + 50 - 20, width: screenWidth, height: 10)
        detail.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.65)
        detail.font = UIFont.systemFont(ofSize: screenWidth/30)
        scrollview.addSubview(detail)
        
        let detail2 = UILabel()
        detail2.text = "振込先"
        detail2.frame = CGRect(x: 30, y: firstheight + 50*3 + 90 - 20, width: screenWidth, height: 10)
        detail2.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.65)
        detail2.font = UIFont.systemFont(ofSize: screenWidth/30)
        scrollview.addSubview(detail2)
    }
    
    func setupscroll(){
        scrollview.frame = view.frame
        scrollview.contentSize = CGSize(width:screenWidth, height: max(firstheight + 50*9 + 290,screenHeight))
        scrollview.backgroundColor = mainColor
        view.addSubview(scrollview)
    }
    
    func setupload(){
        contentview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        self.ActivityIndicator = UIActivityIndicatorView()
        self.ActivityIndicator.frame = CGRect(x: screenWidth/2 - 25, y: screenHeight/2 - 25, width: 50, height: 50)
        self.ActivityIndicator.color = .white
        self.contentview.backgroundColor = UIColor(white: 0, alpha: 0.3)
        self.contentview.addSubview(ActivityIndicator)
        self.view.addSubview(contentview)
        self.contentview.isHidden = true
    }
    
    func setcancelbutton(){
        cancelbutton.frame = CGRect(x: 20, y: firstheight + 50*9 + 90 + 100, width: screenWidth - 40, height: 50)
        cancelbutton.addTarget(self, action: #selector(self.tapButton(_:)), for: UIControl.Event.touchUpInside)
        cancelbutton.setTitle("削除", for: .normal)
        cancelbutton.backgroundColor = UIColor(red: 200/255, green: 25/255, blue: 0, alpha: 1)
        cancelbutton.contentHorizontalAlignment = .center
        cancelbutton.layer.cornerRadius = 20
        scrollview.addSubview(cancelbutton)
    }

    @objc func backhome(_ sender : Any) {
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromLeft
        view.window?.layer.add(transition, forKey: kCATransition)
        self.dismiss(animated: false, completion: nil)
    }

    @objc func tapButton(_ sender : Any) {
        alert()
    }
    
    func alert(){
        let alert = UIAlertController(title: "情報", message: "振込申請を削除しますか？申請金額は売上金額に戻ります", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "削除", style: .destructive) { [self] (action) in
            dismiss(animated: true)
            ActivityIndicator.startAnimating()
            contentview.isHidden = false
            cancelbutton.isUserInteractionEnabled = false
            complete()
            ActivityIndicator.stopAnimating()
            contentview.isHidden = true
        }
        let cancel = UIAlertAction(title: "キャンセル", style: .default) { (action) in
            
        }
        alert.addAction(cancel)
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    
    func alert2(string1 : String = "データの取得に失敗しました", string2: String = "時間を空けてからもう一度お試し下さい" ){
        let alert = UIAlertController(title: "\(string1)", message: "\(string2)", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
            if(string1 == "データの取得に失敗しました"){
            }else{
            }
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    
    
    func complete(){
        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("requesthistory").document(info["documentid"] as! String)
        let db2 = Firestore.firestore().collection("request").document(info["requestdocumentid"] as! String)
        let db3 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("profit").document("profit")
        Firestore.firestore().runTransaction({ [self] (transaction, errorPointer) -> Any? in
            do {
                let profit = self.profit! + (self.info["振込申請金額"]! as! Int)
                transaction.deleteDocument(db)
                transaction.deleteDocument(db2)
                transaction.setData(["profit":profit], forDocument: db3)
            } catch let error as NSError {
                
                errorPointer?.pointee = error
                print("errorrrr")
                dismiss(animated: true)
                return nil
            }
            return nil
        }, completion: { [self] (_, error) in
            if let error = error as NSError? {
                print("トランザクションエラー: \(error.localizedDescription)")
                alert2()
                dismiss(animated: true)
                return
            }else{
                commonpopdown.intext.text = "振込申請をキャンセルしました"
                commonpopdown.popdown()
                dismiss(animated: true)
                
            }
        })
    }

}

