//
//  CoinViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2023/08/22.
//

import UIKit

   
class CoinViewController: UIViewController {
    
    let coinview = SetUpSecondView()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))

        coinview.view.backgroundColor = mainColor
        coinview.secondtableview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        coinview.view.addSubview(coinview.secondtableview)
        view.addSubview(coinview.view)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        coinview.updateListenerTask = coinview.listenForTransactions()

        Task.init{
            Task{
                await coinview.initproducts()
            }
        }
    }

    

    
    override func viewWillDisappear(_ animated: Bool) {
        coinview.updateListenerTask?.cancel()
    }

    
    @objc func backhome(_ sender : Any) {
        let transition = CATransition()
        transition.duration = 0.4
        transition.type = .push
        transition.subtype = .fromLeft
        view.window?.layer.add(transition, forKey: kCATransition)
        self.dismiss(animated: false, completion: nil)
    }


}
