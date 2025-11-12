//
//  cashnumViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2023/10/08.
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore

class cashnumViewController: UIViewController {
    
    var profit : Int!
    var cell2 : CellView!
    var cell4 : CellView!
    var info : [String:Any] = [:]
    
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
    }
    
    func setupcells(){
        let cell1 = CellView(name: "売上金額",name2: "\(String(self.profit))",select : 4, framey : 130,parent : self)
        cell2 = CellView(name: "振込申請金額",name2: "例)10000",select : 1, framey : 180,parent : self)
        let cell3 = CellView(name: "手数料",name2: "200",select : 4, framey : 280 ,parent : self)
        cell4 = CellView(name: "振込金額",name2: "",select : 4, framey : 330 ,parent : self)

        view.addSubview(cell1)
        view.addSubview(cell2)
        view.addSubview(cell3)
        view.addSubview(cell4)
        cell2.number.delegate = self
        
        let lineLayer = CAShapeLayer()
        let linePath = UIBezierPath()
        linePath.move(to: CGPoint(x: 0, y: 230)) // 始点
        linePath.addLine(to: CGPoint(x: screenWidth, y: 230)) // 終点
        lineLayer.path = linePath.cgPath
        lineLayer.strokeColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1).cgColor // 線の色
        lineLayer.lineWidth = 0.1 // 線の幅
        self.view.layer.addSublayer(lineLayer)
        let lineLayer2 = CAShapeLayer()
        let linePath2 = UIBezierPath()
        linePath2.move(to: CGPoint(x: 0, y: 380)) // 始点
        linePath2.addLine(to: CGPoint(x: screenWidth, y: 380)) // 終点
        lineLayer2.path = linePath2.cgPath
        lineLayer2.strokeColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1).cgColor // 線の色
        lineLayer2.lineWidth = 0.1 // 線の幅
        self.view.layer.addSublayer(lineLayer2)
        
    }
    
    func setdetail(){
        let detail = UILabel()
        detail.text = "※振込申請金額は201円以上かつ売上金額以下で申込可能です。"
        detail.frame = CGRect(x: 30, y: 240, width: screenWidth, height: 10)
        detail.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.65)
        detail.font = UIFont.systemFont(ofSize: screenWidth/30)
        view.addSubview(detail)
    }
    
    func setnextbutton(){
        let nextbutton = UIButton()
        nextbutton.frame = CGRect(x: 20, y: screenHeight - 150, width: screenWidth - 40, height: 50)
        nextbutton.addTarget(self, action: #selector(self.tapButton(_:)), for: UIControl.Event.touchUpInside)
        nextbutton.setTitle("確認画面へ進む", for: .normal)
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
    
    func alert(){
        let alert = UIAlertController(title: "エラー", message: "201円以上\(String(self.profit))円以下の範囲に設定してください", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) {[self] (action) in
            cell2.number.text = ""
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    func alert2(){
        let alert = UIAlertController(title: "情報", message: "手数料に200円かかります。確認画面に進んでよろしいですか？", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) { [self] (action) in
            self.info["振込申請金額"] = Int(cell2.number.text!)
            self.info["振込金額"] = Int(cell4.name2)
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let viewController = storyBoard.instantiateViewController(withIdentifier: "cashcheckViewController") as! cashcheckViewController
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
        let cancel = UIAlertAction(title: "キャンセル", style: .default) { (action) in
            
        }
        alert.addAction(cancel)
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    func alert3(){
        let alert = UIAlertController(title: "エラー", message: "入力をしてください", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) {[self] (action) in
            cell2.number.text = ""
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
        if (cell2.number.text != nil && cell2.number.text != ""){
            alert2()
        }else{
            alert3()
        }

    }
    
    

}

extension cashnumViewController: UITextFieldDelegate {
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if let text = textField.text {
            if let number = Int(text) {
                if(number <= 200 || number > self.profit){
                    alert()
                }else{
                    cell4.rightname.text = "\(number - 200)"
                    cell4.name2 = "\(number - 200)"
                }
            }
        }
    }
}
