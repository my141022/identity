//
//  AppDelegate.swift
//  identity
//
//  Created by 森脇悠太 on 2022/04/24.
//

import UIKit
import CoreData
import StoreKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Kronos


var preUID = ""
@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    typealias Transaction = StoreKit.Transaction
    var window: UIWindow?

//    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
//        // アプリの起動時に行う初期化処理を記述します
//
//        return true
//    }
    
//    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
//        let sceneConfig = UISceneConfiguration(
//            name: "Default Configuration",
//            sessionRole: connectingSceneSession.role
//        )
//        sceneConfig.delegateClass = SceneDelegate.self
//        return sceneConfig
//    }

    
    
//    func application(_ application: UIApplication, continue continueUserActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
//        print("ooooooo")
//            guard continueUserActivity.activityType == NSUserActivityTypeBrowsingWeb else { return false }
//            guard let url = continueUserActivity.webpageURL else { return false }
////            let handle = handleUniversalLink(URL: url)
////            return handle
//        return true
//    }


//    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
//        // Universal Linkが受信された場合の処理
//        print("xoxox")
//        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
//              let url = userActivity.webpageURL else {
//            return false
//        }
//        
//        // ここでUniversal LinkからのURLを処理し、適切な画面に移動するロジックを実装します
//        if let navigationController = self.window?.rootViewController as? UINavigationController {
//            // 例：遷移先のViewControllerを生成してナビゲーションスタックに追加する
//            let destinationVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "MainViewController") as! MainViewController
//            navigationController.pushViewController(destinationVC, animated: true)
//            if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
//                let queryItems = components.queryItems {
//                 for queryItem in queryItems {
//                     if queryItem.name == "uid", let uid = queryItem.value {
//                         preUID = uid
//                         let db = Firestore.firestore()
//                         let docRef = db.collection("users").document(preUID)
//                         print(uid)
//                         docRef.getDocument { (document, error) in
//                             if let document = document, document.exists {
//                                 print("test")
//                                 let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//                                 let viewController = storyBoard.instantiateViewController(withIdentifier: "profileViewController") as! profileViewController
//                                 viewController.uid = uid
//                                 let navigationController = UINavigationController(rootViewController: viewController)
//                                 navigationController.modalPresentationStyle = .fullScreen
//                                 destinationVC.present(navigationController, animated: true)
//                             }
//                         }
//                         return true
//                     }
//                 }
//             }
//        }
//        
//
//        
//        return true
//    }
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        // AppDelegate.swiftで、Firebaseを初期化する前に次の行を追加
        UserDefaults.standard.set(true, forKey: "-FIRAnalyticsDebugEnabled")
        FirebaseApp.configure()
        let settings = FirestoreSettings()
        settings.isPersistenceEnabled = true
        Firestore.firestore().settings = settings
//        sleep(2)
        
        return true
    }
    
//    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
////        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
////              let url = userActivity.webpageURL else {
////            return false
////        }
//        
////        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
////        let viewController = storyBoard.instantiateViewController(withIdentifier: "MainViewController") as! MainViewController
////        
////        if let navigationController = UIApplication.shared.windows.first?.rootViewController as? UINavigationController {
////            navigationController.pushViewController(viewController, animated: false)
////            return true
////        } else {
////            return false
////        }
//        return true
//    }
    
//    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
//        print("xoxoxox")
//        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
//                let url = userActivity.webpageURL else {
//            return true
//        }
//        // 任意の画面に遷移させるなどの処理を書く
//        return true
//    }


//
//    func observeTransactionUpdates() {
//        Task(priority: .background) {
//            for await verificationResult in Transaction.updates {
//                guard case .verified(let transaction) = verificationResult else {
//                    continue
//                }
//                
//                if let expirationDate = transaction.expirationDate {
//                    Clock.sync(completion:  { now, offset in
//                        if let currentClockDate = now,
//                           currentClockDate < expirationDate && !transaction.isUpgraded {
//                            // 有効なサブスクリプションなので productId に対応した特典を付与
//                            print("b")
//                            print(transaction.productID)
//                            let string = transaction.productID
//                            let parts = string.split(separator: ".")
//                            guard let uidPart = parts.last else { return }
//                            let uidString = String(uidPart)
////                            subscriptionuid[uidString] = true
//                        }
//                    })
//                }
//
//                await transaction.finish()
//            }
//        }
//    }


    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        
    }

    // MARK: - Core Data stack

//    lazy var persistentContainer: NSPersistentContainer = {
//        
//        let container = NSPersistentContainer(name: "identity")
//        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
//            if let error = error as NSError? {
//                
//                fatalError("Unresolved error \(error), \(error.userInfo)")
//            }
//        })
//        return container
//    }()

    // MARK: - Core Data Saving support

//    func saveContext () {
//        let context = persistentContainer.viewContext
//        if context.hasChanges {
//            do {
//                try context.save()
//            } catch {
//                
//                let nserror = error as NSError
//                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
//            }
//        }
//    }

}


