//
//  WorksViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2023/11/24.
//

import UIKit
import FirebaseFirestore

class WorksViewController: UIViewController, UIScrollViewDelegate {
    
    let mainscrollview = UIScrollView()
    var document : QueryDocumentSnapshot!
    var direction = ""
    var ishidden = false
    let statusBarHeight = UIApplication.shared.statusBarFrame.height
    let navigationBarHeight = UINavigationController().navigationBar.frame.size.height
    var n = 0
    var startPoint : CGPoint!
    let upperview = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()

//        setupnavigationBar()
        setupmainscrollview()
        setupimages()
        setupupperview()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        n = 1
    }
    

//    func setupnavigationBar(){
//        self.navigationController?.navigationBar.barTintColor = mainColor
//        self.navigationController?.navigationBar.isTranslucent = false
//        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
//                                                           style: .done,
//                                                           target: self,
//                                                           action: #selector(backhome))
//    }
    
    func setupupperview(){
        let statusBarHeight = UIApplication.shared.statusBarFrame.height
        let navigationController: UINavigationController = UINavigationController()
        let navigationBarHeight = navigationController.navigationBar.frame.size.height
        upperview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: max(navigationBarHeight + statusBarHeight,screenWidth*0.2))
        upperview.backgroundColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 1)
        let upperleftitem = UIButton(type: .system)
        upperleftitem.setBackgroundImage(UIImage(systemName:"multiply"), for: .normal)
        upperleftitem.frame = CGRect(x: screenWidth*0.05, y: screenWidth*0.14, width: screenWidth*0.05, height: screenWidth*0.045)
        upperleftitem.addTarget(self, action: #selector(backhome), for: .touchUpInside)
        upperview.addSubview(upperleftitem)
        view.addSubview(upperview)
    }
    
    
    func setupmainscrollview(){
        mainscrollview.backgroundColor = mainColor
        mainscrollview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        mainscrollview.delegate = self
        mainscrollview.isPagingEnabled = true
        mainscrollview.showsHorizontalScrollIndicator = false
        self.view.addSubview(mainscrollview)
    }
    
    func setupimages(){
        direction = document.get("direction") as! String
        setimage()
    }
    
    func setimage(){
        let keyToCount = "imageurl"
        let count = self.document.data().keys.filter { $0.contains(keyToCount) }.count

        if(direction == "uptodown"){
            let semaphore  = DispatchSemaphore(value: 0)
            var nextpointy = CGFloat(0)
            for index in 0 ..< (count){
                let imageView = UIImageView()
                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleNavigationBarTap))
                imageView.isUserInteractionEnabled = true
                imageView.addGestureRecognizer(tapGesture)
                DispatchQueue.global().async{ [self] in
                    var data = Data()
                    do{
                        
                        data = try Data(contentsOf: URL(string: document.get("imageurl" + String(index)) as! String )!)
                        
                        
                    }catch{
                    }
                    DispatchQueue.main.async{ [self] in
                        let image = UIImage(data: data)!
                        let reverseaspectRatio = CGFloat(image.size.height / image.size.width)
                        imageView.contentMode = .scaleAspectFit
                        mainscrollview.isPagingEnabled = false
                        imageView.frame = CGRect(x:0, y: nextpointy, width: screenWidth, height: screenWidth * reverseaspectRatio)
                        imageView.image = image
                        nextpointy += screenWidth * reverseaspectRatio
                        mainscrollview.addSubview(imageView)
                        mainscrollview.contentSize = CGSize(width: screenWidth, height: CGFloat(nextpointy))
                        semaphore.signal()
                    }
                    semaphore.wait()
                }
            }
        }else{
            mainscrollview.contentSize = CGSize(width: screenWidth*CGFloat(count), height: 0)
            if(direction == "righttoleft"){
                mainscrollview.contentOffset = CGPoint(x: screenWidth*CGFloat(count - 1), y: 0)

            }
            for index in 0 ..< (count){
                DispatchQueue.global().async{ [self] in
                        var data = Data()
                        do{
                            
                            data = try Data(contentsOf: URL(string: document.get("imageurl" + String(index)) as! String )!)
                        
                            
                        }catch{
                        }
                    DispatchQueue.main.async{ [self] in
                        let image = UIImage(data: data)!
                        let imageView = UIImageView()
                        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleNavigationBarTap))
                        imageView.isUserInteractionEnabled = true
                        imageView.addGestureRecognizer(tapGesture)
                        if(direction == "righttoleft"){
                            imageView.frame = CGRect(x:screenWidth * CGFloat(count - index - 1), y: (screenHeight - screenWidth/image.size.width*image.size.height)/2, width: screenWidth, height: screenWidth/image.size.width*image.size.height)

                        }else if(direction == "lefttoright"){
                            imageView.frame =  CGRect(x:screenWidth * CGFloat(index), y: (screenHeight - screenWidth/image.size.width*image.size.height)/2, width: screenWidth, height: screenWidth/image.size.width*image.size.height)

                        }
                        imageView.image = image
                        imageView.contentMode = .scaleAspectFit
                        mainscrollview.addSubview(imageView)
                        }
                    }
                }
        }
    }
    
    func toggleNavigationBar() {
        print("toggle")
        ishidden.toggle()
        upperview.isHidden = ishidden
//        if(ishidden){
//            mainscrollview.frame.origin.y += navigationBarHeight + statusBarHeight
//        }else{
//            mainscrollview.frame.origin.y -= navigationBarHeight + statusBarHeight
//        }
        
    }
    
//    func scrollViewDidScroll(_ scrollView: UIScrollView) {
//        print("scroll")
//        if(!ishidden && n == 1){
//            ishidden.toggle()
//            navigationController?.setNavigationBarHidden(ishidden, animated: true)
//        }
//    }
    
    func scrollViewWillBeginDragging(scrollView: UIScrollView) {
        print("scroll")
         self.startPoint = scrollView.contentOffset;

     }
  
     // ドラッグ(スクロール)しても y 座標は開始時から動かないようにする(固定)
     func scrollViewDidScroll(scrollView: UIScrollView) {
//         print("scroll")
         scrollView.contentOffset.y = self.startPoint.y
//         if(!ishidden && n == 1){
//             toggleNavigationBar()
//         }

     }
    
    @objc func handleNavigationBarTap() {
        toggleNavigationBar()
    }
    
    @objc func backhome(_ sender : Any) {
        self.dismiss(animated: false, completion: nil)
    }

}
