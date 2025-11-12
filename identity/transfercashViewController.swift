//
//  transfercashViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2023/10/02.
//

import UIKit

class transfercashViewController: UIViewController {
    
    var cell1 : CellView!
    var cell2 : CellView!
    var cell3 : CellView!
    var cell4 : CellView!
    var cell5 : CellView!
    var cell6 : CellView!
    var profit : Int!
    var info : [String:Any] = [:]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "口座情報"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        // キーボード表示時の通知を登録
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)

        // キーボード非表示時の通知を登録
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    
        setcells()
        setdetail1()
        setnextbutton()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func setcells(){
        cell1 = CellView(name: "銀行",name2: "選択してください",select : 0, framey : 130,nextview : "bankViewController",parent : self)
        cell2 = CellView(name: "口座種別",name2: "選択してください",select : 0, framey : 180,nextview : "bankViewController2",parent : self)
        cell3 = CellView(name: "支店コード",name2: "例)123(数字3桁)",select : 1, framey : 230 ,parent : self)
        cell4 = CellView(name: "口座番号",name2: "例)1234567(数字7桁)",select : 1, framey : 280 ,parent : self)
        cell5 = CellView(name: "口座名義(セイ)",name2: "例)ヤマダ",select : 2, framey : 370 ,parent : self)
        cell6 = CellView(name: "口座名義(メイ)",name2: "例)タロウ",select : 2, framey : 420 ,parent : self)
        view.addSubview(cell1)
        view.addSubview(cell2)
        view.addSubview(cell3)
        view.addSubview(cell4)
        view.addSubview(cell5)
        view.addSubview(cell6)
        let lineLayer = CAShapeLayer()
        let linePath = UIBezierPath()
        linePath.move(to: CGPoint(x: 0, y: 330)) // 始点
        linePath.addLine(to: CGPoint(x: screenWidth, y: 330)) // 終点
        lineLayer.path = linePath.cgPath
        lineLayer.strokeColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1).cgColor // 線の色
        lineLayer.lineWidth = 0.1 // 線の幅
        self.view.layer.addSublayer(lineLayer)
        let lineLayer2 = CAShapeLayer()
        let linePath2 = UIBezierPath()
        linePath2.move(to: CGPoint(x: 0, y: 470)) // 始点
        linePath2.addLine(to: CGPoint(x: screenWidth, y: 470)) // 終点
        lineLayer2.path = linePath2.cgPath
        lineLayer2.strokeColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1).cgColor // 線の色
        lineLayer2.lineWidth = 0.1 // 線の幅
        self.view.layer.addSublayer(lineLayer2)
    }
    
    func setdetail1(){
        let detail = UILabel()
        detail.text = "※口座番号が7桁未満の場合は先頭に0をつけてください"
        detail.frame = CGRect(x: 30, y: 340, width: screenWidth, height: 10)
        detail.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.65)
        detail.font = UIFont.systemFont(ofSize: screenWidth/30)
        view.addSubview(detail)
    }
    
    func setnextbutton(){
        let nextbutton = UIButton()
        nextbutton.frame = CGRect(x: 20, y: screenHeight - 150, width: screenWidth - 40, height: 50)
        nextbutton.addTarget(self, action: #selector(self.tapButton(_:)), for: UIControl.Event.touchUpInside)
        nextbutton.setTitle("次へ", for: .normal)
        nextbutton.backgroundColor = UIColor(red: 106/255, green: 110/255, blue: 130/255, alpha: 0.7)
        nextbutton.contentHorizontalAlignment = .center
        nextbutton.layer.cornerRadius = 20
        view.addSubview(nextbutton)
    }
    
    func alert(){
        let alert = UIAlertController(title: "エラー", message: "全て入力してください", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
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
        var a = 0
        var b = 0
        if let text = cell5.text.text, !text.isEmpty {
            a = 1
        }
        if let text = cell6.text.text, !text.isEmpty {
            b = 1
        }
        if(cell1.name2 != "選択してください" && cell2.name2 != "選択してください" && cell3.number.text?.count == 3 && cell4.number.text?.count == 7 && a == 1 && b == 1){
            self.info = ["銀行":cell1.name2,"口座種別":cell2.name2,"支店コード":cell3.number.text!,"口座番号":cell4.number.text!,"口座名義(セイ)":cell5.text.text!,"口座名義(メイ)":cell6.text.text!]
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let viewController = storyBoard.instantiateViewController(withIdentifier: "cashnumViewController") as! cashnumViewController
            viewController.info = self.info
            viewController.profit = self.profit
            let navigationController = UINavigationController(rootViewController: viewController)
            navigationController.modalPresentationStyle = .fullScreen
            let transition = CATransition()
            transition.duration = 0.4
            transition.type = .push
            transition.subtype = .fromRight
            view.window!.layer.add(transition, forKey: kCATransition)
            present(navigationController, animated: false, completion: nil)
        }else{
            alert()
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    @objc func keyboardWillShow(_ notification: Notification) {
        if let userInfo = notification.userInfo,
           let keyboardSize = (userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            // キーボードが表示されたときの処理
            // 例: テキストフィールドをスクロールしてキーボードを避ける
            self.view.frame.origin.y = -keyboardSize.height*0.5
        }
    }

    @objc func keyboardWillHide(_ notification: Notification) {
        self.view.frame.origin.y = 0
    }


}


class CellView: UIView {
    var name: String = ""
    var name2: String = ""
    var framey : CGFloat = 0
    var select : Int = 0
    var nextview: String = ""
    var parent = UIViewController()
    let rightname = UILabel()
    let number = UITextField()
    let text = UITextField()

    // 引数付きのイニシャライザを追加
    init(name: String,name2: String,select : Int, framey : CGFloat,nextview : String = "",parent : UIViewController) {
        // 引数を使用してプロパティを初期化
        self.name = name
        self.name2 = name2
        self.framey = framey
        self.select = select
        self.nextview = nextview
        self.parent = parent
        
        // 親クラスのイニシャライザを呼び出す
        super.init(frame: CGRect.zero)
        
        // カスタム初期化を行います
        setupView()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    private func setupView() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(viewTapped(_ :)))
        backgroundColor = mainColor
        self.frame = CGRect(x: 0, y: framey, width: screenWidth, height: 50)
        let leftname = UILabel()
        leftname.text = self.name
        leftname.frame = CGRect(x: 30, y: 0, width: screenWidth, height: 50)
        leftname.textAlignment = .left
        leftname.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        leftname.isUserInteractionEnabled = true
        leftname.addGestureRecognizer(tapGesture)
        self.addSubview(leftname)
        let lineLayer = CAShapeLayer()
        let linePath = UIBezierPath()
        linePath.move(to: CGPoint(x: 0, y: 0))
        linePath.addLine(to: CGPoint(x: screenWidth, y: 0))
        lineLayer.path = linePath.cgPath
        lineLayer.strokeColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1).cgColor
        lineLayer.lineWidth = 0.1
        layer.addSublayer(lineLayer)
        
        switch self.select {
        case 0:
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(viewTapped(_ :)))
            rightname.text = self.name2 + " >"
            rightname.frame = CGRect(x: 0, y: 0, width: screenWidth - 30, height: 50)
            rightname.textAlignment = .right
            rightname.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.5)
            rightname.addGestureRecognizer(tapGesture)
            rightname.isUserInteractionEnabled = true
            self.addSubview(rightname)
        case 1:
            number.frame = CGRect(x: screenWidth/4, y: 0, width: screenWidth*3/4 - 30, height: 50)
            number.textAlignment = .right
            number.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
            number.keyboardType = UIKeyboardType.numberPad
            number.delegate = self
            number.attributedPlaceholder = NSAttributedString(string: self.name2, attributes: [NSAttributedString.Key.foregroundColor : UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.5)])
            self.addSubview(number)
            
            let toolBar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 0, height: 0))
            toolBar.sizeToFit()
            let spacer = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace, target: self, action: nil)
            let commitButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.done, target: self, action: #selector(commitButtonTapped))
            toolBar.items = [spacer, commitButton]
            number.inputAccessoryView = toolBar
        case 2:
            text.frame = CGRect(x: screenWidth/3, y: 0, width: screenWidth*2/3 - 30, height: 50)
            text.textAlignment = .right
            text.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
            text.delegate = self
            text.attributedPlaceholder = NSAttributedString(string: self.name2, attributes: [NSAttributedString.Key.foregroundColor : UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.5)])
            self.addSubview(text)
            
            let toolBar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 0, height: 0))
            toolBar.sizeToFit()
            let spacer = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace, target: self, action: nil)
            let commitButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.done, target: self, action: #selector(commitButtonTapped))
            toolBar.items = [spacer, commitButton]
            text.inputAccessoryView = toolBar
        case 4:
            rightname.text = self.name2
            rightname.frame = CGRect(x: 0, y: 0, width: screenWidth - 30, height: 50)
            rightname.textAlignment = .right
            rightname.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
            rightname.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
            self.addSubview(rightname)
        default:
            break
            
        }
    }
    
    func move() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "bankViewController") as! bankViewController
        viewController.parentviewcontroller = (self.parent as! transfercashViewController)
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        self.parent.view.window!.layer.add(transition, forKey: kCATransition)
        self.parent.present(navigationController, animated: false, completion: nil)
        
    }
    
    func move2() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let viewController2 = storyBoard.instantiateViewController(withIdentifier: "bankViewController2") as! bankViewController2
        viewController2.parentviewcontroller = (self.parent as! transfercashViewController)
        let navigationController = UINavigationController(rootViewController: viewController2)
        navigationController.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromRight
        self.parent.view.window!.layer.add(transition, forKey: kCATransition)
        self.parent.present(navigationController, animated: false, completion: nil)
        
    }

    
    @objc func viewTapped(_ sender : UITapGestureRecognizer) {
        if(nextview == "bankViewController"){
            move()
        }else if(nextview == "bankViewController2"){
            move2()
        }
    }
                                               
    @objc func commitButtonTapped() {
        self.parent.view.endEditing(true)
    }
    
    @objc func next() {
        
    }
}


extension CellView: UITextFieldDelegate {

    func textFieldDidChangeSelection(_ textField: UITextField) {
        switch self.name{
        case "支店コード":
            print(textField.text!)
            if textField.text!.count > 3 {
                textField.text! = String(textField.text!.prefix(3))
            }
        case "口座番号":
            if textField.text!.count > 7 {
                textField.text! = String(textField.text!.prefix(7))
            }
        default:
            break
        }
        
    }
}
