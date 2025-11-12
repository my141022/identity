
import UIKit
import StoreKit
import SpriteKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Kronos



 
class SetUpSecondView: UIViewController{

    
     
    typealias Transaction = StoreKit.Transaction
    let subcolor = UIColor(red: 200/255,green: 200/255, blue: 200/255, alpha: 1)
    var storeProducts : [Product] = []
    var updateListenerTask : Task<Void, Error>? = nil
    let uuid = UUID()
    let secondtableview = UITableView()
    var ActivityIndicator = UIActivityIndicatorView()
    let contentview = UIView()
    let verifiedview = EmailVerifiedViewController()
    
    let bonus = ["com.SmallCommunity.identity.50coin2":50,
                 "com.SmallCommunity.identity.100coin2":100,
                 "com.SmallCommunity.identity.200coin2":200,
                 "com.SmallCommunity.identity.300coin2":300,
                 "com.SmallCommunity.identity.500coin2":500,
                 "com.SmallCommunity.identity.1000coin2":1000,
                 "com.SmallCommunity.identity.2000coin2":2000,
                 "com.SmallCommunity.identity.3000coin2":3100,
                 "com.SmallCommunity.identity.5000coin2":5200,
                 "com.SmallCommunity.identity.10000coin2":10500]
    
    let bonus2 = ["0",
                 "0",
                 "0",
                 "0",
                 "0",
                 "0",
                 "0",
                 "100",
                 "200",
                 "500"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupload()
        ActivityIndicator.startAnimating()
        contentview.isHidden = false
        self.view.bringSubviewToFront(contentview)

        Task{
            await initproducts()
        }
    }
    

    
    
    override func viewWillAppear(_ animated: Bool) {
            updateListenerTask = listenForTransactions()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        updateListenerTask?.cancel()

    }
    
    func setupload(){
        contentview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        self.contentview.backgroundColor = UIColor(white: 0, alpha: 0.3)
        self.ActivityIndicator = UIActivityIndicatorView()
        self.ActivityIndicator.frame = CGRect(x: screenWidth/2 - 25, y: screenHeight/2 - 25, width: 50, height: 50)
        self.ActivityIndicator.color = .white
        self.contentview.addSubview(ActivityIndicator)
        self.view.addSubview(contentview)
        self.contentview.isHidden = true
        
    }
    
    
    func initsecondtableview(){
        let statusBarHeight = UIApplication.shared.statusBarFrame.size.height
//        print(statusBarHeight)
        let navigationController: UINavigationController = UINavigationController()
        let navigationBarHeight = navigationController.navigationBar.frame.size.height
//        print(navigationBarHeight + statusBarHeight)
        secondtableview.frame = CGRect(x: 0, y: statusBarHeight + navigationBarHeight, width: screenWidth, height: screenHeight)
        secondtableview.dataSource = self
        secondtableview.delegate = self
        secondtableview.backgroundColor = mainColor
        secondtableview.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        secondtableview.contentInset = UIEdgeInsets(top: 0,left: 0, bottom: screenWidth/2,right: 0)
        self.view.addSubview(secondtableview)
        ActivityIndicator.stopAnimating()
        contentview.isHidden = true
        self.view.addSubview(verifiedview.view)

        
    }
    
    func initproducts() async {
            do{
//                var inttoid = [0:"50coin",
//                               1:"100coin",
//                               2:"200coin",
//                               3:"300coin",
//                               4:"500coin",
//                               5:"1000coin",
//                               6:"2000coin",
//                               7:"3000coin",
//                               8:"5000coin",
//                               9:"10000coin"]
                    storeProducts = try await Product.products(for:["com.SmallCommunity.identity.50coin2",
                                                                     "com.SmallCommunity.identity.100coin2",
                                                                     "com.SmallCommunity.identity.200coin2",
                                                                     "com.SmallCommunity.identity.300coin2",
                                                                     "com.SmallCommunity.identity.500coin2",
                                                                     "com.SmallCommunity.identity.1000coin2",
                                                                     "com.SmallCommunity.identity.2000coin2",
                                                                     "com.SmallCommunity.identity.3000coin2",
                                                                     "com.SmallCommunity.identity.5000coin2",
                                                                     "com.SmallCommunity.identity.10000coin2"])
                
                storeProducts.sort(by: { a, b -> Bool in
                    return a.price < b.price
                })
                initsecondtableview()
            }catch{
                
            }
        
    }
    
    
    
    func purchase(indexPath: IndexPath) async throws -> Transaction? {
        guard !storeProducts.isEmpty else {
            print("Store products are empty")
            return nil
        }

        do {
            let result = try await storeProducts[indexPath.row].purchase()
            ActivityIndicator.stopAnimating()
            contentview.isHidden = true

            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                try await addcoin(transaction: transaction)
                await transaction.finish()
                print("Returning transaction")
                return transaction

            case .userCancelled, .pending:
                print("Cancelled or pending")
                return nil

            default:
                print("Default nil")
                return nil
            }

        } catch {
            // Handle errors thrown during the purchase
            print("Error during purchase: \(error)")
            return nil
        }
    }
        
        
    func addcoin(transaction : Transaction)async throws{
        let post = try await Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("coin").document("coin").getDocument()
        guard let data = post.data() else { throw NSError(domain: "error", code: -1) }
            var coin = data["coin"] as! Int
            var cointmp = 0
//        print(transaction.productID)
        if let num = bonus[transaction.productID]{
            coin = coin + num
            cointmp = cointmp + num
        }else{
            throw NSError(domain: "error", code: -1)
        }
        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("coin").document("coin")
        let db2 = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("history").document()
            try await db.setData(["coin":coin])
        Clock.sync(completion:  { now, offset in
            if let now0 = now{
                db2.setData([
                    "date":Timestamp(date: now0),
                    "coin":cointmp,
                    "content":"コイン購入"
                ]){error in
                    if error != nil{
                        print("error")
                    }else{
                        Task{
                            do {
                                try await transaction.finish()
                            } catch {
                            }
                        }
                    }
                }
            }
        })
    }
    

    

    func isPurchased(_ productIdentifier: String) async throws -> Bool {
        //Get the most recent transaction receipt for this `productIdentifier`.
        guard let result = await Transaction.latest(for: productIdentifier) else {
            //If there is no latest transaction, the product has not been purchased.
            return false
        }

        let transaction = try checkVerified(result)

        //Ignore revoked transactions, they're no longer purchased.

        //For subscriptions, a user can upgrade in the middle of their subscription period. The lower service
        //tier will then have the `isUpgraded` flag set and there will be a new transaction for the higher service
        //tier. Ignore the lower service tier transactions which have been upgraded.
        return transaction.revocationDate == nil && !transaction.isUpgraded
    }
    
    
    func listenForTransactions() -> Task<Void, Error> {
        return Task(priority: .background) {
            //Iterate through any transactions which didn't come from a direct call to `purchase()`.
//            print(Transaction.updates)
            for await result in Transaction.updates {
              do {
                  let transaction = try self.checkVerified(result)
                    //Deliver content to the user.
//                    await self.updatePurchasedIdentifiers(transaction)
                    //Always finish a transaction.
                  try await addcoin(transaction: transaction)
//                    await transaction.finish()
                } catch {
                    //StoreKit has a receipt it can read but it failed verification. Don't deliver content to the user.
                    print("Transaction failed verification")
                 }
           }
        }
    }
    
    

    
    func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        //Check if the transaction passes StoreKit verification.
        switch result {
        case .unverified:
            //StoreKit has parsed the JWS but failed verification. Don't deliver content to the user.
            throw StoreError.failedVerification
        case .verified(let safe):
            //If the transaction is verified, unwrap and return it.
            return safe
        }
        
        
    }
    
    enum StoreError: Error {
        case failedVerification
    }
    
    
    
    
    

    

}


extension SetUpSecondView: UITableViewDataSource {
    
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return storeProducts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = UITableViewCell(style: UITableViewCell.CellStyle.default, reuseIdentifier: "cell")
        
        
        let frameview = UIView()
        frameview.backgroundColor = mainColor
        frameview.layer.borderColor = subcolor.cgColor
        frameview.layer.borderWidth = 1
        frameview.layer.cornerRadius = 20
        frameview.frame = CGRect(x: screenWidth/20, y: screenWidth/20, width: screenWidth*18/20, height: screenHeight/6 -  screenWidth*2/20)
        frameview.layer.shadowColor = subcolor.cgColor
        frameview.layer.shadowOffset = CGSize(width: 1, height: 1)
        frameview.layer.shadowRadius = 0
        frameview.layer.shadowOpacity = 3
//        frameview.layer.
        cell.contentView.addSubview(frameview)
        
        let price = UILabel()
        price.frame = CGRect(x: screenWidth*6/8, y: screenHeight/15, width: screenWidth/4, height: screenWidth/15)
        price.text = "\(storeProducts[indexPath.row].displayPrice)"
        price.textColor = subcolor
//        price.backgroundColor = .red
        cell.contentView.addSubview(price)
        
        
        let coinimage = UIImageView()
        coinimage.frame = CGRect(x: screenWidth/11, y: screenHeight/20, width: screenWidth/7, height: screenWidth/7)
        coinimage.tintColor = .white
        
        let image = UIImage(systemName: "c.circle")
        let config = UIImage.SymbolConfiguration(pointSize: 10, weight: UIImage.SymbolWeight(rawValue: 1)!)
        coinimage.image = image
        coinimage.preferredSymbolConfiguration = config
//        coinimage
        
        cell.contentView.addSubview(coinimage)
        
        let explain = UILabel()
        explain.frame = CGRect(x: screenWidth/3.5, y: screenHeight/17, width: screenWidth/2, height: screenWidth/15)
        explain.textColor = subcolor
        explain.text = storeProducts[indexPath.row].displayName
//        print(storeProducts[indexPath.row].displayName)
        cell.contentView.addSubview(explain)
        
        let explain2 = UILabel()
        explain2.frame = CGRect(x: screenWidth/3.5, y: screenHeight/12, width: screenWidth/2, height: screenWidth/15)
        explain2.textColor = subcolor
        explain2.text = "+ \(bonus2[indexPath.row]) ボーナスcoin"
        cell.contentView.addSubview(explain2)
        
        cell.backgroundColor = mainColor

        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return screenHeight/6
        
    }
    
    
}

extension SetUpSecondView: UITableViewDelegate {
    
    
    
    // セルがタップされたときの処理を書く
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)   {
        tableView.deselectRow(at: indexPath as IndexPath, animated: true)
        ActivityIndicator.startAnimating()
        contentview.isHidden = false
        self.view.bringSubviewToFront(contentview)
        if(Auth.auth().currentUser?.isEmailVerified == false){
            verifiedview.view.isHidden = false
            ActivityIndicator.stopAnimating()
            contentview.isHidden = true
            verifiedview.onlyEmailVerified()
        }else{
            Task{
                do {
                    if try  await purchase(indexPath: indexPath) != nil{
                        print("購入します！")
                    }
                } catch {
                    print("Failed purchase for : ")
                }
                
            }
            
        }
    }
    
    // スクロールしたときの処理を書く
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        
        
        
        return
    }
    
}

