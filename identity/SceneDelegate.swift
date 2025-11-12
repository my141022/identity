//
//  SceneDelegate.swift
//  identity
//
//  Created by 森脇悠太 on 2022/04/24.
//

import UIKit
//var universalurl : URL!

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

//
//    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
//        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
//        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
//        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
//        guard let _ = (scene as? UIWindowScene) else { return }
////        
////        guard let _ = (scene as? UIWindowScene) else { return }
////        let window = UIWindow(windowScene: scene as! UIWindowScene)
////        self.window = window
////
////        let vc = MainTabBarController()
////        window.rootViewController = vc
//    }
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        print("willconnectto")
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        let window = UIWindow(windowScene: windowScene)
        
        // ルートビューコントローラーとして UINavigationController を作成し、MainViewController をその中に配置します
        let navigationController = UINavigationController(rootViewController: MainViewController())
//        navigationController.setNavigationBarHidden(true, animated: false)
        window.rootViewController = navigationController
        self.window = window
        window.makeKeyAndVisible()
        guard let userActivity = connectionOptions.userActivities.first(where: { $0.webpageURL != nil }) else { return }
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb else { return }
        guard let url = userActivity.webpageURL else { return }
        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
           let queryItems = components.queryItems {
            for queryItem in queryItems {
                if queryItem.name == "uid", let uid = queryItem.value {
                    // UIDに基づいた画面遷移の処理を行います
                    print("UID:\(uid)")
                    guard let navigationController = self.window?.rootViewController as? UINavigationController else {
                        fatalError("Root view controller is not a navigation controller")
                    }
                    
                // 遷移先のビューコントローラーを生成します
                    let storyboard = UIStoryboard(name: "Main", bundle: nil)
                    let destinationVC = storyboard.instantiateViewController(withIdentifier: "profileViewController") as! profileViewController
                    destinationVC.uid = uid
                    preUID = uid
                    navigationController.pushViewController(destinationVC, animated: true)
                }
            }
        }

    }


    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb else { return }
        print("ghghgh")
        if let url = userActivity.webpageURL {
//            universalurl = url
            
            // URLからクエリパラメーターを取得します
            if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
               let queryItems = components.queryItems {
                for queryItem in queryItems {
                    if queryItem.name == "uid", let uid = queryItem.value {
                        // UIDに基づいた画面遷移の処理を行います
                        print("UID:\(uid)")
                        guard let navigationController = self.window?.rootViewController as? UINavigationController else {
                            fatalError("Root view controller is not a navigation controller")
                        }
                        
                    // 遷移先のビューコントローラーを生成します
                        let storyboard = UIStoryboard(name: "Main", bundle: nil)
                        let destinationVC = storyboard.instantiateViewController(withIdentifier: "profileViewController") as! profileViewController
                        destinationVC.uid = uid
                        preUID = uid
                        navigationController.pushViewController(destinationVC, animated: true)
                    }
                }
            }
        }
    }


    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {

        print("called scene openURLContexts")
        if let url = URLContexts.first?.url {
            print(url)
        }
    }


}

