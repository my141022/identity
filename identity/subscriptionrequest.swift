//
//  subscriptionrequest.swift
//  identity
//
//  Created by 森脇悠太 on 2023/10/08.
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore

class subscriptionrequest: UIViewController {
    
    var profit : Int! = 0
    var cell1 : CellView!
    var cell2 : CellView!
    var cell3 : CellView!
    var info : [String:Any] = [:]
    let nextbutton = UIButton()
    var ActivityIndicator: UIActivityIndicatorView!
    let contentview = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "振込申請金額の入力"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        setupcells()
        setdetail()
        setnextbutton()
        setupwaiting()
    }
    
    func setupwaiting(){
        self.ActivityIndicator = UIActivityIndicatorView()
        self.ActivityIndicator.frame = CGRect(x: screenWidth/2 - 25, y: screenHeight/2 - 25, width: 50, height: 50)
        self.ActivityIndicator.color = .white
        self.contentview.addSubview(ActivityIndicator)
        self.contentview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        self.contentview.backgroundColor = UIColor(white: 0, alpha: 0.3)
        self.contentview.isUserInteractionEnabled = false
        self.contentview.isHidden = true
        self.view.addSubview(contentview)
    }
    
    func setupcells(){
        cell1 = CellView(name: "Tier1",name2: "例)500",select : 1, framey : 130,parent : self)
        cell2 = CellView(name: "Tier2",name2: "例)1500",select : 1, framey : 180,parent : self)
        cell3 = CellView(name: "Tier3",name2: "例)3000",select : 1, framey : 230 ,parent : self)

        view.addSubview(cell1)
        view.addSubview(cell2)
        view.addSubview(cell3)
        cell2.number.delegate = self
        
        let lineLayer = CAShapeLayer()
        let linePath = UIBezierPath()
        linePath.move(to: CGPoint(x: 0, y: 280)) // 始点
        linePath.addLine(to: CGPoint(x: screenWidth, y: 280)) // 終点
        lineLayer.path = linePath.cgPath
        lineLayer.strokeColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1).cgColor // 線の色
        lineLayer.lineWidth = 0.1 // 線の幅
        self.view.layer.addSublayer(lineLayer)
//        let lineLayer2 = CAShapeLayer()
//        let linePath2 = UIBezierPath()
//        linePath2.move(to: CGPoint(x: 0, y: 380)) // 始点
//        linePath2.addLine(to: CGPoint(x: screenWidth, y: 380)) // 終点
//        lineLayer2.path = linePath2.cgPath
//        lineLayer2.strokeColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1).cgColor // 線の色
//        lineLayer2.lineWidth = 0.1 // 線の幅
//        self.view.layer.addSublayer(lineLayer2)
        
    }
    
    func setdetail(){
        let detail = UILabel()
        detail.numberOfLines = 0
        detail.text = "※実際に売られる価格は+20%となり、細かい数値は多少変化する場合がございます。例)1000円→1200円,またサブスクリプションが実装されるまでには数日かかります。これはアプリ版のサブスクリプションで、web版の価格はプロフィールの編集から設定された金額になります"
        detail.frame = CGRect(x: 20, y: 290, width: screenWidth*14/15, height: 10)
        detail.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.65)
        detail.font = UIFont.systemFont(ofSize: screenWidth/30)
        detail.sizeToFit() 
        view.addSubview(detail)
    }
    
    func setnextbutton(){
        
        nextbutton.frame = CGRect(x: 20, y: screenHeight - 150, width: screenWidth - 40, height: 50)
        nextbutton.addTarget(self, action: #selector(self.tapButton(_:)), for: UIControl.Event.touchUpInside)
        nextbutton.setTitle("申請する", for: .normal)
        nextbutton.backgroundColor = UIColor(red: 106/255, green: 110/255, blue: 130/255, alpha: 0.7)
        nextbutton.contentHorizontalAlignment = .center
        nextbutton.layer.cornerRadius = 20
        view.addSubview(nextbutton)
    }
    
//    func getprofitdata(){
//        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("profit").document("profit")
//        db.getDocument { (document, error) in
//            if let document = document{
//                self.profit = (document["profit"] as! Int)
//            }
//        }
//    }
    
//    func alert(){
//        let alert = UIAlertController(title: "エラー", message: "201円以上\(String(self.profit))円以下の範囲に設定してください", preferredStyle: .alert)
//        
//        let ok = UIAlertAction(title: "OK", style: .default) {[self] (action) in
//            cell2.number.text = ""
//        }
//        alert.addAction(ok)
//        present(alert, animated: true, completion: nil)
//    }
    
    func alert2(){
        let alert = UIAlertController(title: "情報", message: "申請を行います。よろしいですか？", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) { [self] (action) in
            nextbutton.isEnabled = false
            self.contentview.isUserInteractionEnabled = true
            self.contentview.isHidden = false
            ActivityIndicator.startAnimating()
            self.view.bringSubviewToFront(contentview)
            let db = Firestore.firestore()
            let docRef = db.collection("subscriptionrequest").document()
            if let cell1Double = Double(cell1.number.text!),
               let cell2Double = Double(cell2.number.text!),
               let cell3Double = Double(cell3.number.text!) {
                let oneMonthPlus20Percent = cell1Double * 1.2
                let threeMonthsPlus20Percent = cell2Double * 1.2
                let sixMonthsPlus20Percent = cell3Double * 1.2
                docRef.setData([
                    "tier1": cell1.number.text,
                    "tier2": cell2.number.text,
                    "tier3": cell3.number.text,
                    "Z-tier1+20%": String(oneMonthPlus20Percent),
                    "Z-tier2+20%": String(threeMonthsPlus20Percent),
                    "Z-tier3+20%": String(sixMonthsPlus20Percent),
                    "uid":Auth.auth().currentUser!.uid,
                    "productid1":"com.SmallCommunity.identity.1." + "\(Auth.auth().currentUser!.uid)",
                    "productid2":"com.SmallCommunity.identity.2." + "\(Auth.auth().currentUser!.uid)",
                    "productid3":"com.SmallCommunity.identity.3." + "\(Auth.auth().currentUser!.uid)"
                ]) { err in
                    self.contentview.isUserInteractionEnabled = false
                    self.contentview.isHidden = true
                    self.ActivityIndicator.stopAnimating()
                    nextbutton.isEnabled = true
                    if let err = err {
                        print("データを保存できませんでした: \(err)")
                        alert3()
                    } else {
                        print("データが正常に保存されました")
                        self.dismiss(animated: false, completion: nil)
                    }
                }
            }
        }
        let cancel = UIAlertAction(title: "キャンセル", style: .default) { (action) in
            
        }
        alert.addAction(cancel)
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
//    
    func alert3(){
        let alert = UIAlertController(title: "エラー", message: "入力を確認してください", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) {[self] (action) in
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    func alert4(){
        let alert = UIAlertController(title: "エラー", message: "すべてのフォームに金額を入力してください。(円の入力は不要)", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) {[self] (action) in
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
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
        if (cell1.number.text != nil && cell1.number.text != "" && cell2.number.text != nil && cell2.number.text != "" && cell3.number.text != nil && cell3.number.text != "" && isInteger(input: cell1.number.text!) == true && isInteger(input: cell2.number.text!) == true && isInteger(input: cell3.number.text!) == true){
            alert2()
        }else{
            alert4()
        }

    }
    
    func isInteger(input: String) -> Bool {
        return Int(input) != nil
    }
    
    

}

extension subscriptionrequest: UITextFieldDelegate {
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if let text = textField.text {
            if let number = Int(text) {
                if(number > 100000){
                    alert3()
                    textField.text = ""
                }
            }else{
                alert3()
                textField.text = ""
            }
        }
    }
}
