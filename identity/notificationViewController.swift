//
//  notificationViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2022/08/19.
//

import UIKit

class notificationViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = "通知"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        let mainColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 1)
        
        view.backgroundColor = mainColor

        // Do any additional setup after loading the view.
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
