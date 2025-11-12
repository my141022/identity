//
//  MemberViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2023/08/16.


//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Kronos
import StoreKit





class MemberViewController: UIViewController {
    
    typealias Transaction = StoreKit.Transaction
    var preuidname = ""
    var membercoin : [Int] = []
    let buttoncolor = UIColor(red: 106/255, green: 110/255, blue: 130/255, alpha: 1)
    let subscribe = subscribebutton()
    let subscribe2 = subscribebutton()
    let subscribe3 = subscribebutton()
    var selectedsubscribe = subscribebutton()
    let purchase = UIButton()
    var rect = CGSize(width: 0, height: 0)
    let detail4 = UILabel()
    let detail2 = UILabel()
    var storeProducts : [Product] = []
    var ActivityIndicator: UIActivityIndicatorView!
    let contentview = UIView()
    var date : Date!
    var issubscribe = false
    var uid = ""
    let verifiedview = EmailVerifiedViewController()
    var subscriptionlebel = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(verifiedview.view)

        allfunc()
        Task{
            await initproducts()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        setupdetaillabel4()
    }
    
    func allfunc(){
        self.view.backgroundColor = mainColor
        setupwaiting()
        selectedsubscribe = subscribe
        setupmemberlabel()
        setupdetaillabel()
        setupdetaillabel2()
        setupsubscribe()
        setuppurchase()

    }
    
    func initproducts() async {
        self.contentview.isUserInteractionEnabled = true
        self.contentview.isHidden = false
        ActivityIndicator.startAnimating()
        self.view.bringSubviewToFront(contentview)
        purchase.isEnabled = false
        do{
            storeProducts = try await Product.products(for:["com.SmallCommunity.identity.1." + "\(uid)","com.SmallCommunity.identity.2." + "\(uid)","com.SmallCommunity.identity.3." + "\(uid)"])
//            print(storeProducts)
            storeProducts.sort(by: { a, b -> Bool in
                return (a.subscription?.subscriptionPeriod.value)! < (b.subscription?.subscriptionPeriod.value)!
            })
            if storeProducts.count == 3 {
                updateUI()
                issubscribe = true
                setupdetails()
            }
            setupdetaillabel3()
            setupdetaillabel4()
            
        }catch{
            setupdetaillabel3()
            setupdetaillabel4()
        }
        
    }
    
    func setupdetails(){
        setupdetaillabel5()
        setupdetaillabel6()
        setupdetaillabel7()
        setupdetaillabel8()
        setupdetaillabel9()
        setupdetaillabel10()
        setupdetaillabel11()
        setupdetaillabel12()
        setupdetaillabel13()
        setupdetaillabel14()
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
    
    func setupmemberlabel(){
        let memberlabel = UILabel()
        memberlabel.frame = CGRect(x: screenWidth/19, y: screenHeight/30, width: screenWidth*18/19, height: screenWidth/19)
        var sub1 = String(self.preuidname.prefix(14))
        if (self.preuidname.count > 14){
            sub1 = sub1 + "..."
        }
        sub1 = sub1 + "の会員情報"
        memberlabel.text = sub1
        memberlabel.textColor = .white
        memberlabel.font = UIFont.boldSystemFont(ofSize: 17)
        view.addSubview(memberlabel)
    }
    
    func setupdetaillabel(){
        let detail = UILabel()
        detail.textColor = UIColor(cgColor: subcolor)
        var sub1 = String(self.preuidname.prefix(14))
        if (self.preuidname.count > 14){
            sub1 = sub1 + "..."
        }
        detail.text = "コミュニティに参加し、会員限定の特典をゲットしよう！コミュニティの一員となると" + sub1 + "の会員限定の投稿欄の閲覧やコミュニティ内でのチャットをする事ができるようになります。"
        detail.numberOfLines = 0;
        detail.font = UIFont.systemFont(ofSize: screenWidth/30, weight: .light)
        
        rect = detail.sizeThatFits(CGSize(width: screenWidth*17/19, height: CGFloat.greatestFiniteMagnitude))
        
        detail.frame = CGRect(x: screenWidth/19, y: screenHeight/13, width: screenWidth*17/19, height: rect.height)
        view.addSubview(detail)
    }
    
    func setupdetaillabel2(){
        detail2.frame = CGRect(x: screenWidth/19, y: screenHeight/10.9 + rect.height, width: screenWidth*17/19, height: screenWidth/19)
        detail2.text = "会員費(Tier1):"
        detail2.textColor = .white
        
        detail2.font = UIFont.boldSystemFont(ofSize: 14)
        view.addSubview(detail2)
    }
    
    func setupdetaillabel3(){
        let detail3 = UILabel()
        detail3.textColor = UIColor(cgColor: subcolor)
        detail3.font = UIFont.systemFont(ofSize: screenWidth/30, weight: .light)
        detail3.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height, width: screenWidth*17/19, height: screenWidth/25)
        detail3.text = "追加で購入するとその分の期間が延長されます。"
        view.addSubview(detail3)
        if(issubscribe){
            detail3.isHidden = true
            detail2.text = "会員費:"
        }
    }
    
    func setupdetaillabel4(){
        if(issubscribe){
            detail4.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height, width: screenWidth*17/19, height: screenWidth/25)
        }else{
            detail4.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25, width: screenWidth*17/19, height: screenWidth/25)
        }
        detail4.textColor = UIColor(cgColor: subcolor)
        detail4.font = UIFont.systemFont(ofSize: screenWidth/30, weight: .light)
        let formatter = DateFormatter()
        formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "yyyy年MM月dd日 HH:mm", options: 0, locale: Locale(identifier: "ja_JP"))
        
            Clock.sync(completion:  { [self] now, offset in
                let docRef = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(preUID)
                docRef.getDocument { [self] (document, error) in
                    self.contentview.isUserInteractionEnabled = false
                    self.contentview.isHidden = true
                    self.ActivityIndicator.stopAnimating()
                    purchase.isEnabled = true
                    if let document = document, document.exists {
                        let timestamp = document["date"] as! Timestamp
                        let subscription = document["subscription"] as! Bool
                        let date0 = timestamp.dateValue()
                        if let now0 = now{
                            if(date0 > now0){
                                if(subscription){
                                    issubscribe = true
                                    detail4.text = "サブスクライブ済み"
//                                    detail4.text = "サブスクライブ済み 次回の更新 : " + formatter.string(from: date0)
                                }else{
                                    detail4.text = formatter.string(from: date0) + "まで購入済みです。"
                                }
                            }else{
                                detail4.text = "未会員"
                            }
                        }else{
                            self.alert()
                        }
                    } else {
                        detail4.text = "未会員"
                    }
                }
                
            })
        view.addSubview(detail4)
    }
    
    func setupdetaillabel5(){
        let detail = UILabel()
        detail.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25*3, width: screenWidth*17/19, height: screenWidth/25)
        detail.text = "利用規約"
        detail.textColor = .white
        
        detail.font = UIFont.boldSystemFont(ofSize: 14)
        view.addSubview(detail)
    }
    
    func setupdetaillabel6() {
        let detail = UILabel()
        detail.textColor = UIColor(cgColor: subcolor)
        detail.font = UIFont.systemFont(ofSize: screenWidth/30, weight: .light)
        detail.numberOfLines = 0
        
        // ラベルに表示するテキスト
        let text = "このサブスクリプションに加入することで、利用規約 と プライバシーポリシー に同意したものとします。"
        
        // NSAttributedStringの作成
        let attributedText = NSMutableAttributedString(string: text)
        
        // テキスト内の "利用規約" と "プライバシーポリシー" を青色にする
        attributedText.addAttribute(.foregroundColor, value: UIColor.systemBlue, range: NSRange(location: 20, length: 4)) // 利用規約
        attributedText.addAttribute(.foregroundColor, value: UIColor.systemBlue, range: NSRange(location: 27, length: 10)) // プライバシーポリシー
        
        // ラベルにNSAttributedStringを設定
        detail.attributedText = attributedText
        
        // ラベルのサイズを計算して設定
        let labelSize = detail.sizeThatFits(CGSize(width: screenWidth*17/19, height: CGFloat.greatestFiniteMagnitude))
        detail.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25*5, width: screenWidth*17/19, height: labelSize.height)
        
        // タップジェスチャーを追加
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(labelTapped(_:)))
        detail.isUserInteractionEnabled = true
        detail.addGestureRecognizer(tapGesture)
        
        view.addSubview(detail)
    }
    
    func setupdetaillabel7(){
        let detail = UILabel()
        detail.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25*8, width: screenWidth*17/19, height: screenWidth/25)
        detail.text = "自動継続課金"
        detail.textColor = .white
        
        detail.font = UIFont.boldSystemFont(ofSize: 14)
        view.addSubview(detail)
    }
    
    func setupdetaillabel8(){
        let detail = UILabel()
        detail.textColor = UIColor(cgColor: subcolor)
        detail.font = UIFont.systemFont(ofSize: screenWidth/30, weight: .light)
        detail.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25*10, width: screenWidth*17/19, height: screenWidth/25)
        detail.text = "契約期間は、期限が切れる24時間以内に自動更新の解除がされない場合、自動更新されます。"
        detail.numberOfLines = 0
        detail.sizeToFit()
        view.addSubview(detail)
    }
    
    func setupdetaillabel9(){
        let detail = UILabel()
        detail.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25*13, width: screenWidth*17/19, height: screenWidth/25)
        detail.text = "解約方法"
        detail.textColor = .white
        
        detail.font = UIFont.boldSystemFont(ofSize: 14)
        view.addSubview(detail)
    }
    
    func setupdetaillabel10(){
        let detail = UILabel()
        detail.textColor = UIColor(cgColor: subcolor)
        detail.font = UIFont.systemFont(ofSize: screenWidth/30, weight: .light)
        detail.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25*15, width: screenWidth*17/19, height: screenWidth/25)
        detail.text = "設定>iTunes StoreとApp Store>Apple ID>Apple IDを表示>サブスクリプションからキャンセルで解約できます。"
        detail.numberOfLines = 0
        detail.sizeToFit()
        view.addSubview(detail)
    }
    
    func setupdetaillabel11(){
        let detail = UILabel()
        detail.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25*18, width: screenWidth*17/19, height: screenWidth/25)
        detail.text = "契約期間の確認"
        detail.textColor = .white
        
        detail.font = UIFont.boldSystemFont(ofSize: 14)
        view.addSubview(detail)
    }
    
    func setupdetaillabel12(){
        let detail = UILabel()
        detail.textColor = UIColor(cgColor: subcolor)
        detail.font = UIFont.systemFont(ofSize: screenWidth/30, weight: .light)
        detail.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25*20, width: screenWidth*17/19, height: screenWidth/25)
        detail.text = "解約方法と同様の手順で契約期間の確認をいただけます。"
        detail.numberOfLines = 0
        view.addSubview(detail)
    }
    
    func setupdetaillabel13(){
        let detail = UILabel()
        detail.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25*22, width: screenWidth*17/19, height: screenWidth/25)
        detail.text = "解約・キャンセル"
        detail.textColor = .white
        
        detail.font = UIFont.boldSystemFont(ofSize: 14)
        view.addSubview(detail)
    }
    
    func setupdetaillabel14(){
        let detail = UILabel()
        detail.textColor = UIColor(cgColor: subcolor)
        detail.font = UIFont.systemFont(ofSize: screenWidth/30, weight: .light)
        detail.frame = CGRect(x: screenWidth/13, y: screenWidth/1.57 + rect.height + screenWidth/25*24, width: screenWidth*17/19, height: screenWidth/25)
        detail.text = "解約は上記の方法以外ではできません。また、キャンセルは翌月より反映されます。そのため、当月分のキャンセルは受け付けておりません。"
        detail.numberOfLines = 0
        detail.sizeToFit()
        view.addSubview(detail)
    }

    
    @objc func labelTapped(_ gesture: UITapGestureRecognizer) {
        guard let detailLabel = gesture.view as? UILabel else { return }
        
        // タップされた位置を取得
        let location = gesture.location(in: detailLabel)
        
        // タップされた位置の文字列を取得
        if let tappedString = getTappedString(for: detailLabel, at: location) {
            // 特定の文字列がタップされた場合の処理
            if tappedString == "利用規約" {
                openURL(for: "https://identitysmallcommunity.com/EULA.html")
            } else if tappedString == "プライバシーポリシー" {
                openURL(for: "https://identitysmallcommunity.com")
            }
        }
    }
    
    private func getTappedString(for label: UILabel, at location: CGPoint) -> String? {
        guard let attributedText = label.attributedText else { return nil }
        
        // タップされた位置の文字列を取得
        let layoutManager = NSLayoutManager()
        let textContainer = NSTextContainer(size: CGSize(width: label.frame.width, height: CGFloat.greatestFiniteMagnitude))
        let textStorage = NSTextStorage(attributedString: attributedText)
        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)
        
        textContainer.lineFragmentPadding = 0
        textContainer.lineBreakMode = label.lineBreakMode
        textContainer.maximumNumberOfLines = label.numberOfLines
        
        let indexOfCharacter = layoutManager.characterIndex(for: location, in: textContainer, fractionOfDistanceBetweenInsertionPoints: nil)
        let range = NSRange(location: 0, length: attributedText.length)
        var substring = ""
        
        attributedText.enumerateAttributes(in: range, options: []) { attributes, range, _ in
            let attributeRange = NSRange(location: range.location, length: range.length)
            if attributeRange.contains(indexOfCharacter) {
                // attributedSubstring(from:)メソッドを使用して非OptionalのStringを取得する
                let string = (attributedText.string as NSString).substring(with: range)
                substring = string
            }
        }
        
        return substring.isEmpty ? nil : substring
    }
    
    // URLを開くメソッド
    private func openURL(for urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
    
    
    func setupsubscribe(){
        subscribe.frame = CGRect(x: screenWidth/19, y: detail2.frame.origin.y + detail2.frame.height + 5, width:screenWidth*5/19, height: screenWidth*4/19)
        subscribe.backgroundColor = mainColor
        subscribe.layer.borderWidth = 1
        subscribe.layer.borderColor = CGColor(red: 255, green: 255, blue: 255, alpha: 1)
        subscribe.addTarget(self,action: #selector(selectedbutton(_:)),
                            for: UIControl.Event.touchUpInside)
        subscribe.spannum = 1
        subscribe.pricenum = CGFloat(self.membercoin[0])
        subscribe.price.text = "\(self.membercoin[0])" + "coin"
        subscribe.span.text = "1ヶ月"
        subscribe.num = 0
        view.addSubview(subscribe)
        
        subscribe2.frame = CGRect(x: screenWidth*7/19, y: detail2.frame.origin.y + detail2.frame.height + 5, width: screenWidth*5/19, height: screenWidth*4/19)
        subscribe2.addTarget(self,action: #selector(selectedbutton(_:)),
                             for: UIControl.Event.touchUpInside)
        subscribe2.spannum = 3
        subscribe2.pricenum = CGFloat(self.membercoin[1])
        subscribe2.price.text = "\(self.membercoin[0] * 3)" + "coin"
        subscribe2.span.text = "3ヶ月"
        subscribe2.num = 1
        view.addSubview(subscribe2)
        
        subscribe3.frame = CGRect(x: screenWidth*13/19, y: detail2.frame.origin.y + detail2.frame.height + 5, width: screenWidth*5/19, height: screenWidth*4/19)
        subscribe3.addTarget(self,action: #selector(selectedbutton(_:)),
                             for: UIControl.Event.touchUpInside)
        subscribe3.spannum = 6
        subscribe3.pricenum = CGFloat(self.membercoin[2])
        subscribe3.price.text = "\(self.membercoin[0] * 6)" + "coin"
        subscribe3.span.text = "6ヶ月"
        subscribe3.num = 2
        view.addSubview(subscribe3)
    }
    
    func updateUI(){
        subscribe.price.text = "\(self.storeProducts[0].displayPrice)"
        
        subscribe2.price.text = "\(self.storeProducts[1].displayPrice)"
        
        subscribe3.price.text = "\(self.storeProducts[2].displayPrice)"
        
        purchase.setTitle( "Tier" + String(selectedsubscribe.num + 1)  +  "のサブスクリプションをする", for: .normal)
        
    }
    
    func setuppurchase(){
        purchase.frame = CGRect(x: screenWidth/19, y: screenWidth/1.9 + rect.height, width: screenWidth*17/19, height: screenWidth*2/19)
        purchase.addTarget(self,action: #selector(buttonpurchase(_:)),
                           for: UIControl.Event.touchUpInside)
        purchase.backgroundColor = UIColor(red: 106/255, green: 110/255, blue: 130/255, alpha: 1)
        purchase.contentHorizontalAlignment = .center
        
        if(issubscribe){
            purchase.setTitle(selectedsubscribe.span.text!  +  "のサブスクリプションをする", for: .normal)
        }else{
            purchase.setTitle(selectedsubscribe.price.text!  + "で" + selectedsubscribe.span.text!  +  "分を購入する", for: .normal)
        }
        purchase.layer.cornerRadius = 20
        view.addSubview(purchase)
    }
    
    
    func alert(string1 : String = "データの取得に失敗しました", string2: String = "時間を空けてからもう一度お試し下さい" ){
        let alert = UIAlertController(title: "\(string1)", message: "\(string2)", preferredStyle: .alert)
        
        let ok = UIAlertAction(title: "OK", style: .default) {[self] (action) in
            if(string1 == "データの取得に失敗しました"){
                dismiss(animated: true)
            }else{
                
            }
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    
    @objc func selectedbutton(_ sender : UIButton) {
        subscribe.layer.borderWidth = 0
        subscribe2.layer.borderWidth = 0
        subscribe3.layer.borderWidth = 0
        subscribe.backgroundColor = buttoncolor
        subscribe2.backgroundColor = buttoncolor
        subscribe3.backgroundColor = buttoncolor
        selectedsubscribe = sender as! subscribebutton
        sender.backgroundColor = mainColor
        sender.layer.borderWidth = 1
        sender.layer.borderColor = CGColor(red: 255, green: 255, blue: 255, alpha: 1)
        if(issubscribe){
            purchase.setTitle(selectedsubscribe.span.text!  +  "のサブスクリプションをする", for: .normal)
        }else{
            purchase.setTitle(selectedsubscribe.price.text!  + "で" + selectedsubscribe.span.text!  +  "分を購入する", for: .normal)
        }
    }
    
    @IBAction func openURLButtonTapped(_ sender: UIButton) {
        if let url = URL(string: "https://identitysmallcommunity.com/EULA.html") {
            UIApplication.shared.open(url)
        }
    }
    
    @IBAction func openURLButtonTapped2(_ sender: UIButton) {
        if let url = URL(string: "https://identitysmallcommunity.com") {
            UIApplication.shared.open(url)
        }
    }
    
    
    
    @objc func buttonpurchase(_ sender: Any) {
        if(!issubscribe){
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let viewController = storyBoard.instantiateViewController(withIdentifier: "PurchaseViewController") as! PurchaseViewController
            viewController.modalPresentationStyle = .fullScreen
            viewController.preuidname = self.preuidname
            viewController.pricenum = selectedsubscribe.pricenum
            viewController.spannum = selectedsubscribe.spannum
            viewController.presentationController?.delegate = self
            present(viewController, animated: true, completion: nil)
        }else{
            if(Auth.auth().currentUser?.isEmailVerified == false){
                verifiedview.view.isHidden = false
                ActivityIndicator.stopAnimating()
                contentview.isHidden = true
                verifiedview.onlyEmailVerified2()
                self.view.bringSubviewToFront(verifiedview.view)
                return
            }
            let products = storeProducts // storeProducts を同期的に取得
            Task {
                do {
                    purchase.isEnabled = false
                    self.contentview.isUserInteractionEnabled = true
                    self.contentview.isHidden = false
                    ActivityIndicator.startAnimating()
                    self.view.bringSubviewToFront(contentview)
                    let transaction = try await purchase(product: products[selectedsubscribe.num])
                    let transactionId = String(transaction.id)
                    let db = Firestore.firestore().collection("users").document(self.uid).collection("transaction").document(transactionId)
                    try db.setData(["uid":Auth.auth().currentUser!.uid]) { [self] error in
                        self.contentview.isUserInteractionEnabled = false
                        self.contentview.isHidden = true
                        self.ActivityIndicator.stopAnimating()
                        purchase.isEnabled = true
                        if let error = error {
                            print("Error setting document: \(error.localizedDescription)")
                        } else {
                            Task{
                                do {
                                    try await transaction.finish()
                                    commonpopdown.intext.text = "サブスクリプションが購入されました"
                                    self.presentingViewController?.dismiss(animated: true){
                                        commonpopdown.popdown()
                                    }
                                    Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document("follow").getDocument { [self] (document, error) in
                                    let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document("follow")
                                    let db2 = Firestore.firestore().collection("users").document(self.uid).collection("follower").document("follower")
                                        if let document = document, document.exists {
                                            db.updateData([self.uid : true])
                                            db2.updateData([Auth.auth().currentUser!.uid : true])
                                        }else{
                                            db.setData([self.uid : true])
                                            db2.setData([Auth.auth().currentUser!.uid : true])
                                        }
                                
                                    }
                                } catch {
                                }
                            }
                            print("Document successfully set!")
                        }
                    }
                            
                    
                } catch {
                    // エラーメッセージを表示
                    let errorMessage = getErrorMessage(error: error)
                    self.contentview.isUserInteractionEnabled = false
                    self.contentview.isHidden = true
                    self.ActivityIndicator.stopAnimating()
                    purchase.isEnabled = true
                    print(errorMessage)
                    alert()
                }
            }
        }
    }
    
    
    
    func purchase(product: Product) async throws -> Transaction  {
        // Product.PurchaseResultの取得
        let purchaseResult: Product.PurchaseResult
        do {
            purchaseResult = try await product.purchase()
        } catch Product.PurchaseError.productUnavailable {
            throw SubscribeError.productUnavailable
        } catch Product.PurchaseError.purchaseNotAllowed {
            throw SubscribeError.purchaseNotAllowed
        } catch {
            throw SubscribeError.otherError
        }
        
        // VerificationResultの取得
        let verificationResult: VerificationResult<Transaction>
        switch purchaseResult {
        case .success(let result):
            verificationResult = result
        case .userCancelled:
            throw SubscribeError.userCancelled
        case .pending:
            throw SubscribeError.pending
        @unknown default:
            throw SubscribeError.otherError
        }
        
        // Transactionの取得
        switch verificationResult {
        case .verified(let transaction):
            return transaction
        case .unverified:
            throw SubscribeError.failedVerification
        }
    }
    
    
    
    enum SubscribeError: LocalizedError {
        case userCancelled // ユーザーによって購入がキャンセルされた
        case pending // クレジットカードが未設定などの理由で購入が保留された
        case productUnavailable // 指定した商品が無効
        case purchaseNotAllowed // OSの支払い機能が無効化されている
        case failedVerification // トランザクションデータの署名が不正
        case otherError // その他のエラー
    }
    
    
    private func getErrorMessage(error: Error) -> String {
        switch error {
        case SubscribeError.userCancelled:
            return "ユーザーによって購入がキャンセルされました"
        case SubscribeError.pending:
            return "購入が保留されています"
        case SubscribeError.productUnavailable:
            return "指定した商品が無効です"
        case SubscribeError.purchaseNotAllowed:
            return "OSの支払い機能が無効化されています"
        case SubscribeError.failedVerification:
            return "トランザクションデータの署名が不正です"
        default:
            return "不明なエラーが発生しました"
        }
    }
        
    func purchasebysubscription(product: Transaction,exist:Bool) {
            Clock.sync(completion:  { [self] now, offset in
                if let newdate = now {
                    purchasebysubscription2(now0: newdate,product:product,exist:exist)
                    self.contentview.isUserInteractionEnabled = false
                    self.contentview.isHidden = true
                    self.ActivityIndicator.stopAnimating()
                    purchase.isEnabled = true
            }else {
                self.contentview.isUserInteractionEnabled = false
                self.contentview.isHidden = true
                self.ActivityIndicator.stopAnimating()
                purchase.isEnabled = true
                alert()
           }
        })
        }
    
    
    func purchasebysubscription2(now0: Date, product: Transaction,exist:Bool) {
        let string = product.productID
        let parts = string.split(separator: ".")
        guard let uidPart = parts.last else {
            return
        }
        let uidString = String(uidPart)
        let parts2 = string.components(separatedBy: ".")
        var secondFromRight = ""
        if parts2.count >= 2 {
            secondFromRight = parts2[parts2.count - 2]
        }
        
        let db0 = Firestore.firestore().collection("users").document(uidString)
        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("owner").document(uidString)
        let db2 = Firestore.firestore().collection("users").document(uidString).collection("member").document("member")
        let db4 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("history").document()
        let db5 = Firestore.firestore().collection("users").document(uidString).collection("profithistory").document()
        let db6 = Firestore.firestore().collection("users").document(uidString).collection("profit").document("profit")
        let db7 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follow").document(uidString)
        let db8 = Firestore.firestore().collection("users").document(uidString).collection("follower").document("follower")
        
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).firestore.runTransaction({ (transaction, errorPointer) -> Any? in
            do {
                var firstdate: Date!
                var date: Date!
                var restdate: Int!
                let price = NSDecimalNumber(decimal: product.price!).doubleValue
                let document0: DocumentSnapshot = try transaction.getDocument(db0)
                let document2: DocumentSnapshot = try transaction.getDocument(db6)
                if(exist){
                    
                    
                    let document: DocumentSnapshot = try transaction.getDocument(db)
                    if document.data()?.keys.contains("firstdate") == true {
                        let timestamp2 = document.data()?["firstdate"] as! Timestamp
                        firstdate = timestamp2.dateValue()
                    } else {
                        firstdate = now0
                    }
                    let timestamp = document.data()?["date"] as! Timestamp
                    let timestampDate = timestamp.dateValue()
                    date = timestampDate
                    if document.data()?.keys.contains("restdate") == false {
                        restdate = Int(date.timeIntervalSince(now0))
                    }else{
                        restdate = document.data()?["restdate"] as! Int
                    }
                }else{
                    firstdate = now0
                    restdate = 0
                }
                
                var profit = document2.data()?["profit"] as! Int
                profit = profit + Int(0.72 * price)
                let name = document0.data()?["name"] as! String
                let whatiam = document0.data()?["whatiam"] as! String
                let imageurl = document0.data()?["imageurl"] as! String
                let profileimagepath = document0.data()?["profileimagepath"] as! String
                transaction.setData(["uid": uidString,"firstdate": Timestamp(date: firstdate),"subscription":true,"subscriptionlebel":secondFromRight,"restdate":restdate,"date": Timestamp(date: product.expirationDate!),"name": name ,"whatiam":whatiam,"imageurl":imageurl,"profileimagepath":profileimagepath], forDocument: db)
                transaction.setData([Auth.auth().currentUser!.uid: true], forDocument: db2, merge: true)
                transaction.setData(["content": "\(commonprofileusername )がサブスクリプションTier\(Int(secondFromRight))を1ヶ月分更新", "date": Timestamp(date: now0),"profit":0.72*price], forDocument: db5, merge: true)
                transaction.setData(["profit":profit], forDocument: db6, merge: true)
                transaction.setData(["uid" : uidString,"name":name,"whatiam":whatiam,"imageurl":imageurl,"profileimagepath":profileimagepath], forDocument: db7, merge: true)
                transaction.setData([Auth.auth().currentUser!.uid : true], forDocument: db8, merge: true)
            } catch let error as NSError {
                errorPointer?.pointee = error
                return nil
            }
            return nil
        }, completion: { (_, error) in
            if let error = error {
                
                print(error)
                self.contentview.isUserInteractionEnabled = false
                self.contentview.isHidden = true
                self.ActivityIndicator.stopAnimating()
                self.purchase.isEnabled = true
                switch error{
                case DataError.alreadysubscribeError:
                    self.alert5()
                default:
                    self.alert()
                    break
                }
                
            } else {
                Task{
                    do {
                        try await product.finish()
                    } catch {
                    }
                }
                self.contentview.isUserInteractionEnabled = false
                self.contentview.isHidden = true
                self.ActivityIndicator.stopAnimating()
                self.purchase.isEnabled = true
                commonpopdown.intext.text = "サブスクリプションが購入されました"
                self.presentingViewController?.dismiss(animated: true){
                    commonpopdown.popdown()
                }
            }
        })
    }
    
    enum DataError: Error {
        case dataNotFound
        case databaseError
        case alreadysubscribeError
    }

    func alert5(){
        let alert = UIAlertController(title: "エラー", message: "すでに同じサブスクリプションに加入しています", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
            //            self.dismiss(animated: true, completion: nil)
        }
        alert.addAction(ok)
        //ここまで追加
        self.present(alert, animated: true, completion: nil)
    }
}

class subscribebutton: UIButton{
    
    var span = UILabel()
    var price = UILabel()
    var spannum = CGFloat()
    var pricenum = CGFloat()
    var num = Int()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        customDesign()
    }
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        customDesign()
    }
    
    override func prepareForInterfaceBuilder() {
        super.prepareForInterfaceBuilder()
        customDesign()
    }
    
    private func customDesign() {
        layer.cornerRadius = screenWidth/40
        backgroundColor = UIColor(red: 106/255, green: 110/255, blue: 130/255, alpha: 1)
        self.span.frame = CGRect(x: screenWidth/60, y: screenWidth/60, width:screenWidth*5/19 - screenWidth/60, height: screenWidth/25)
        self.span.font = UIFont.systemFont(ofSize: screenWidth/28)
        self.span.textColor = .white
        
        addSubview(self.span)
        
        self.price.frame = CGRect(x: screenWidth/60 , y: screenWidth*2.8/19, width:screenWidth*5/19 - screenWidth/60, height: screenWidth/25)
        self.price.font = UIFont.systemFont(ofSize: screenWidth/28, weight: .light)
        self.price.textColor = .white
        addSubview(self.price)
        
    }
    
    
    
}

extension MemberViewController: UIAdaptivePresentationControllerDelegate {
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        //      self.getdate()
        allfunc()
        print("comebackkkk")
    }
}






