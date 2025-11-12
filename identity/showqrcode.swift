//
//  showqrcode.swift
//  identity
//
//  Created by 森脇悠太 on 2023/12/22.
//

import UIKit
import QRCode
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Photos
import SwiftQRScanner
import AVFoundation


class showqrcode: UIViewController, UIGestureRecognizerDelegate {
    
    var imageView = UIImageView()
    let blackbackground = UIView()
    let whitebackground = UIView()
    let imageview = UIImageView()
    let loadview = loadingview()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(loadview)
        loadview.startAnimating()
        title = "QRCode"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        self.view.backgroundColor = mainColor
        navigationItem.leftBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"arrow.left"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(backhome))
        navigationItem.rightBarButtonItem = UIBarButtonItem(image:UIImage(systemName:"qrcode.viewfinder"),
                                                           style: .done,
                                                           target: self,
                                                           action: #selector(scanQRCodeWithExtraOptions))
        navigationItem.rightBarButtonItem?.tintColor = .white
        generateqrcode()
        downloadqrcode()
        checkmark()
    }
    
    func generateqrcode(){
        let doc = QRCode.Document(utf8String: String(Auth.auth().currentUser!.uid) + "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa", errorCorrection: .high)
//        str.removeLast(30)これ使ってaaaaを削除
//        let backgroundImage = UIImage(named: "qrcodeicon")
//        doc.design.style.background = QRCode.FillStyle.Image(image: backgroundImage)

        // The red component color
        let white_color = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
        doc.design.shape.eye = QRCode.EyeShape.RoundedRect()
        doc.design.shape.onPixels = QRCode.PixelShape.CurvePixel()
        doc.design.shape.pupil = QRCode.PupilShape.Circle()
      doc.design.style.onPixels = QRCode.FillStyle.Solid(6/255, 10/255, 30/255)
        doc.design.style.eye   = QRCode.FillStyle.Solid(6/255, 10/255, 30/255,alpha:0.9)
        doc.design.style.onPixels = QRCode.FillStyle.Solid(6/255, 10/255, 30/255,alpha: 0.8)
//        doc.design.shape.onPixels = QRCode.PixelShape.Square(insetFraction: 0.1)
        
        
        doc.design.additionalQuietZonePixels = 2
        doc.design.style.backgroundFractionalCornerRadius = 4
//        doc.logoTemplate = QRCode.LogoTemplate(
//            image: (UIImage(named: "qrcodeicon")?.cgImage)!, path: CGPath(rect: CGRect(x: 0.43, y: 0.43, width: 0.14, height: 0.14), transform: nil),
//            inset: 0
//        )

//        let qrCodeWithLogo = doc.uiImage(dimension: 300)
        let generated = doc.cgImage(CGSize(width: 1600, height: 1600))
        let qrcodeimage = UIImage(cgImage: generated!)
        imageView = UIImageView(image: qrcodeimage)
        imageView.frame = CGRect(x: screenWidth*2/15, y: screenHeight/5, width: screenWidth*11/15, height: screenWidth*11/15)
        self.view.addSubview(imageView)
        loadview.stopAnimating()
        loadview.isHidden = true
    }
    
    func downloadqrcode(){
        let uiview1 = UIView()
        uiview1.backgroundColor = .white
        uiview1.layer.cornerRadius = screenWidth*1/15
        uiview1.frame = CGRect(x: screenWidth*2/15, y: screenHeight/5 + screenWidth*11/15 + 15, width: screenWidth*11/15/2 - 5, height: screenWidth*3/15)
        self.view.addSubview(uiview1)
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.showShareSheet))
        tap.delegate = self
        tap.numberOfTapsRequired = 1
        uiview1.addGestureRecognizer(tap)
        
        let uiimageview1 = UIImageView()
        uiimageview1.frame = CGRect(x: screenWidth*11/15/4 - 15, y: screenWidth*3/15/2 - 25, width:25, height: 30)
        uiimageview1.image = UIImage(systemName:"square.and.arrow.up")
        uiimageview1.tintColor = mainColor
        uiview1.addSubview(uiimageview1)
        let imagetext1 = UILabel()
        imagetext1.text = "共有"
        imagetext1.frame = CGRect(x: 0, y: screenWidth*3/15/2, width: screenWidth*11/15/2 - 5, height: screenWidth*3/15/2)
        imagetext1.textAlignment = NSTextAlignment.center
        imagetext1.textColor = mainColor
        imagetext1.font = UIFont.systemFont(ofSize: screenWidth*0.03)
        uiview1.addSubview(imagetext1)
        
        let uiview2 = UIView()
        uiview2.backgroundColor = .white
        uiview2.layer.cornerRadius = screenWidth*1/15
        uiview2.frame = CGRect(x: screenWidth*2/15 + screenWidth*11/15/2 + 5, y: screenHeight/5 + screenWidth*11/15 + 15, width: screenWidth*11/15/2 - 5, height: screenWidth*3/15)
        self.view.addSubview(uiview2)
        let tap2 = UITapGestureRecognizer(target: self, action: #selector(self.showdownloadSheet))
        tap2.delegate = self
        tap2.numberOfTapsRequired = 1
        uiview2.addGestureRecognizer(tap2)
        
        let uiimageview2 = UIImageView()
        uiimageview2.frame = CGRect(x: screenWidth*11/15/4 - 15, y: screenWidth*3/15/2 - 20, width: 25, height: 25)
        uiimageview2.image = UIImage(systemName:"arrow.down.to.line")
        uiimageview2.tintColor = mainColor
        uiview2.addSubview(uiimageview2)
        let imagetext2 = UILabel()
        imagetext2.text = "保存"
        imagetext2.frame = CGRect(x: 0, y: screenWidth*3/15/2, width: screenWidth*11/15/2 - 5, height: screenWidth*3/15/2)
        imagetext2.textAlignment = NSTextAlignment.center
        imagetext2.textColor = mainColor
        imagetext2.font = UIFont.systemFont(ofSize: screenWidth*0.03)
        uiview2.addSubview(imagetext2)
    }
    
    func checkmark(){
        blackbackground.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0)
        blackbackground.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        blackbackground.isUserInteractionEnabled = false
        view.addSubview(blackbackground)
        
        
        whitebackground.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0)
        whitebackground.frame = CGRect(x: screenWidth/2 - 40, y: screenHeight/2 - 40 , width: 80, height: 80)
        whitebackground.isUserInteractionEnabled = false
        blackbackground.addSubview(whitebackground)
        
        imageview.frame = CGRect(x: screenWidth/2 - 20, y: screenHeight/2 - 20 , width: 40, height: 40)
        imageview.image = UIImage(systemName:"checkmark")
        imageview.alpha = 0
        imageview.isUserInteractionEnabled = false
        imageview.tintColor = mainColor
        blackbackground.addSubview(imageview)
    }
    
    @IBAction func showShareSheet() {
        share()
        }
    
    @objc private func showdownloadSheet(){
        if let image = imageView.image {
            // 写真を保存する
            UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
        }
        blackbackground.isUserInteractionEnabled = true
        blackbackground.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.7)
        whitebackground.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.7)
        imageview.alpha = 0.7
        UIView.animate(withDuration: 1.5, delay: 0.7, options: [.curveEaseIn], animations: { [self] in
            blackbackground.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0)
            whitebackground.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0)
            imageview.alpha = 0
        }, completion: { [self] _ in
            blackbackground.isUserInteractionEnabled = false
        })
    }
    
    @objc func image(_ image: UIImage, didFinishSavingWithError error: NSError?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            // エラーが発生した場合
            print("保存に失敗しました。エラー: \(error.localizedDescription)")
        } else {
            // 保存が成功した場合
            print("保存が完了しました。")
        }
    }

    @objc func backhome(_ sender : Any) {
        self.dismiss(animated: false, completion: nil)
    }
    
    @objc  func goloadqr(_ sender : UITapGestureRecognizer) {
        loadview.isHidden = false
        loadview.startAnimating()
        var configuration = QRScannerConfiguration()
        configuration.cameraImage = UIImage(named: "camera")
        configuration.flashOnImage = UIImage(named: "flash-on")
        configuration.galleryImage = UIImage(named: "photos")
        
        let scanner = QRCodeScannerController(qrScannerConfiguration: configuration)
        scanner.delegate = self


        self.present(scanner, animated: true, completion: nil)
        loadview.isHidden = true
        loadview.stopAnimating()
    }
    
    @objc  func scanQRCodeWithExtraOptions(_ sender: Any) {
        loadview.isHidden = false
        loadview.startAnimating()
        //Configuration for QR Code Scanner
        var configuration = QRScannerConfiguration()
        configuration.cameraImage = UIImage(named: "camera")
        configuration.flashOnImage = UIImage(named: "flash-on")
        configuration.galleryImage = UIImage(named: "photos")
        configuration.uploadFromPhotosTitle = "アルバムから読み取る"
        configuration.title = "QRコードの読み込み"
        configuration.hint = "QRコードを枠内に収めてください"
        
        
        let scanner = QRCodeScannerController(qrScannerConfiguration: configuration)
        scanner.delegate = self
        self.present(scanner, animated: true, completion: nil)
        loadview.isHidden = true
        loadview.stopAnimating()
    }
    
    func share(){
        loadview.isHidden = false
        loadview.startAnimating()
        //シェアする内容
        let text = "QRコードを共有"
        let itemSource = ShareActivityItemSource(shareImage: imageView.image!, shareText: text)

        let items = [imageView.image!, text, itemSource] as [Any]
        let activityViewController = UIActivityViewController(activityItems: items, applicationActivities: nil)

        present(activityViewController, animated: true, completion: nil)
        loadview.isHidden = true
        loadview.stopAnimating()
    }

}





import LinkPresentation

class ShareActivityItemSource: NSObject, UIActivityItemSource {
    var shareText: String
    var shareImage: UIImage
    var linkMetaData = LPLinkMetadata()

    init(shareImage: UIImage, shareText: String) {
        self.shareImage = shareImage
        self.shareText = shareText
        let imageProvider = NSItemProvider(object: shareImage)
        linkMetaData.imageProvider = imageProvider
        linkMetaData.title = shareText
        super.init()
    }

    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        return UIImage(named: "AppIcon") as Any
    }

    func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        return nil
    }

    func activityViewControllerLinkMetadata(_ activityViewController: UIActivityViewController) -> LPLinkMetadata? {
        return linkMetaData
    }
}

class ShareItem<T>: NSObject, UIActivityItemSource {
    
    private let item: T
    
    init(_ item: T) {
        self.item = item
    }
    
    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        return item
    }
    
    func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        return activityViewControllerPlaceholderItem(activityViewController)
    }
}

//struct ContentView_Previews: PreviewProvider {
//    static var previews: some View {
//        ContentView()
//    }
//}


//class loadqrcode: UIViewController {
//        
//    @IBAction func scanQRCode(_ sender: Any) {
//    
//        //Simple QR Code Scanner
//        let scanner = QRCodeScannerController()
//        scanner.delegate = self
//        self.present(scanner, animated: true, completion: nil)
//    }
//    
//    @IBAction func scanQRCodeWithExtraOptions(_ sender: Any) {
//        
//        //Configuration for QR Code Scanner
//        var configuration = QRScannerConfiguration()
//        configuration.cameraImage = UIImage(named: "camera")
//        configuration.flashOnImage = UIImage(named: "flash-on")
//        configuration.galleryImage = UIImage(named: "photos")
//        
//        let scanner = QRCodeScannerController(qrScannerConfiguration: configuration)
//        scanner.delegate = self
//        self.present(scanner, animated: true, completion: nil)
//    }
//    
//}

extension showqrcode: QRScannerCodeDelegate {
    func qrScannerDidFail(_ controller: UIViewController, error: QRCodeError) {
        print("error:\(error.localizedDescription)")
    }
    
    func qrScanner(_ controller: UIViewController, scanDidComplete result: String) {
        self.dismiss(animated: true) {
            self.dismiss(animated: true) {
                // This closure is executed after the dismissal animation completes
                print("Dismissal completed")
                
                // Your additional code can go here if needed
                var result2 = result
                result2.removeLast(30)
                print(result2)
                preUID = result2
                
                let db = Firestore.firestore()
                let docRef = db.collection("users").document(preUID)
                docRef.getDocument { (document, error) in
                    if let document = document, document.exists {
//                        print("Success")
                        DispatchQueue.main.async {
                            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
                            let viewController = storyBoard.instantiateViewController(withIdentifier: "profileViewController") as! profileViewController
                            viewController.uid = result2
                            let navigationController = UINavigationController(rootViewController: viewController)
                            navigationController.modalPresentationStyle = .fullScreen
                            self.present(navigationController, animated: true, completion: nil)
                        }
                    } else {
                        // Handle the case when the document doesn't exist
                    }
                }
            }
        }
    }
    
    func qrScannerDidCancel(_ controller: UIViewController) {
        print("SwiftQRScanner did cancel")
    }
}
