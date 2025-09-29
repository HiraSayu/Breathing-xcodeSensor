//
//  ViewController.swift
//  Device_Motion
//
//  Created by 平原　早雪 on 2025/09/23.
//

import UIKit
import CoreMotion
import AVFoundation // --- ここを追加 --- (音声再生に必要)

class ViewController: UIViewController {
    
    
    //ジャイロ
    @IBOutlet weak var xGyroLabel: UILabel!
    @IBOutlet weak var yGyroLabel: UILabel!
    @IBOutlet weak var zGyroLabel: UILabel!
    
    //加速度
    @IBOutlet weak var xAccelLabel: UILabel!
    @IBOutlet weak var yAccelLabel: UILabel!
    @IBOutlet weak var zAccelLabel: UILabel!
    
    //重力ベクトル
    @IBOutlet weak var xGravLabel: UILabel!
    @IBOutlet weak var yGravLabel: UILabel!
    @IBOutlet weak var zGravLabel: UILabel!
    
    //姿勢
    @IBOutlet weak var pitchLabel: UILabel!
    @IBOutlet weak var rollLabel: UILabel!
    @IBOutlet weak var yawLabel: UILabel!
    
    let motionManager = CMMotionManager()
    
    // --- ここから追加 ---
    var audioPlayerA: AVAudioPlayer?
    var audioPlayerB: AVAudioPlayer?
    
    // 基準となるgravityZの値を保存する変数（Optional型で初期値はnil）
    var referenceGravityZ: Double?
    // 現在のgravityZの値をクラス内で保持するための変数
    var currentGravityZ: Double = 0.0
    // --- ここまで追加 ---
    
    // ★★★ 加速度の「向き」を記録するための変数を追加 ★★★
        // 0:ニュートラル, 1:プラス方向, -1:マイナス方向
        var lastAccelerationDirection: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        setupAudioPlayers() //音声用
        
        // キューを実行する間隔（秒数）
               motionManager.deviceMotionUpdateInterval = 0.1
               // キューで実行するクロージャ
               let handler:CMDeviceMotionHandler = {(motionData:CMDeviceMotion?, error:Error?) -> Void in
                   self.motionAnimation(motionData, error: error as NSError?)
               }
               // 更新で実行するキューを登録してモーションセンサーをスタートする
               motionManager.startDeviceMotionUpdates(to: OperationQueue.main, withHandler: handler)
    }
    
    // --- ここから追加 ---
        /// Storyboard上のボタンから接続するアクション
        @IBAction func recordButtonTapped(_ sender: UIButton) {
            // ボタンが押された時点のgravityZの値を基準値として保存
            referenceGravityZ = currentGravityZ
            print("基準値を記録しました: \(referenceGravityZ ?? 0.0)")
        }
        
        /// オーディオプレイヤーをセットアップするメソッド
        func setupAudioPlayers() {
            // A.mp3のパスを探してプレイヤーを準備
            guard let soundAPath = Bundle.main.path(forResource: "do_long_edit", ofType: "wav") else {
                print("エラー: do_long_edit.wavが見つかりません")
                return
            }
            do {
                audioPlayerA = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: soundAPath))
                audioPlayerA?.prepareToPlay()
            } catch {
                print("エラー: do_long_edit.wavのプレイヤー作成に失敗しました - \(error.localizedDescription)")
            }
            
            // B.mp3のパスを探してプレイヤーを準備
            guard let soundBPath = Bundle.main.path(forResource: "fa_long_edit", ofType: "wav") else {
                print("エラー: fa_long_edit.wavが見つかりません")
                return
            }
            do {
                audioPlayerB = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: soundBPath))
                audioPlayerB?.prepareToPlay()
            } catch {
                print("エラー: fa_long_edit.wavのプレイヤー作成に失敗しました - \(error.localizedDescription)")
            }
        }
        // --- ここまで追加 ---
    //A.mp3
    
    // デバイスモーションセンサーで定期的に実行するメソッド
     func motionAnimation(_ motionData:CMDeviceMotion?, error:NSError?) {
         if let motion = motionData {
             
             // ジャイロスコープ（回転角速度）
             // X軸回り回転角速度
             var gyroX = motion.rotationRate.x
             gyroX = round(gyroX*100)/100
             xGyroLabel.text = String(gyroX)
             // Y軸回り回転角速度
             var gyroY = motion.rotationRate.y
             gyroY = round(gyroY*100)/100
             yGyroLabel.text = String(gyroY)
             // Z軸回り回転角速度
             var gyroZ = motion.rotationRate.z
             gyroZ = round(gyroZ*100)/100
             zGyroLabel.text = String(gyroZ)
     
             // 加速度センサー（移動加速度）
             // X軸方向加速度
             var accelX = motion.userAcceleration.x
             accelX = round(accelX*1000)/1000
             xAccelLabel.text = String(accelX)
             // Y軸方向加速度
             var accelY = motion.userAcceleration.y
             accelY = round(accelY*1000)/1000
             yAccelLabel.text = String(accelY)
             // Z軸方向加速度
             var accelZ = motion.userAcceleration.z
             //accelZ = round(accelZ*1000)/1000
             accelZ = round(accelZ)
             zAccelLabel.text = String(accelZ)
             
             // 重力ベクトル
             // 加速度のX成分
             var gravityX = motion.gravity.x
             gravityX = round(gravityX*100)/100
             xGravLabel.text = String(gravityX)
             // 加速度のY成分
             var gravityY = motion.gravity.y
             gravityY = round(gravityY*100)/100
             yGravLabel.text = String(gravityY)
             // 加速度のZ成分
             var gravityZ = motion.gravity.z
             //gravityZ = round(gravityZ*100)/100 丸処理無くしてみた
             zGravLabel.text = String(gravityZ)
             
             // 姿勢センサー（回転角度 ラジアン）
             // ピッチ（X軸回り回転角度）
             var pitch = motion.attitude.pitch
             pitch = round(pitch*100)/100
             pitchLabel.text = String(pitch)
             // ロール（Y軸回り回転角度）
             var roll = motion.attitude.roll
             roll = round(roll*100)/100
             rollLabel.text = String(roll)
             // ヨー（Z軸回り回転角度）
             var yaw = motion.attitude.yaw
             yaw = round(yaw*100)/100
             yawLabel.text = String(yaw)
             
             
             // --- ここから変更・追加 ---
             // 現在の値をプロパティに保存して、クラス内のどこからでも使えるようにする
             currentGravityZ = gravityZ
             
             // 基準値(referenceGravityZ)がnilでない場合のみ、比較処理を行う
             //いったんコメントアウト
//             if let referenceZ = referenceGravityZ {
//                 
//                 // 現在の値が基準値を上回った場合
//                 if currentGravityZ > referenceZ {
//                     // Aが再生中でなければ再生する
//                     if audioPlayerA?.isPlaying == false {
//                         audioPlayerB?.stop() // 念のためBを停止
//                         audioPlayerA?.play()
//                         print("A.mp3 を再生 (現在値: \(currentGravityZ), 基準値: \(referenceZ))")
//                     }
//                 }
//                 // 現在の値が基準値を下回った場合
//                 else if currentGravityZ < referenceZ {
//                      // Bが再生中でなければ再生する
//                     if audioPlayerB?.isPlaying == false {
//                         audioPlayerA?.stop() // 念のためAを停止
//                         audioPlayerB?.play()
//                         print("B.mp3 を再生 (現在値: \(currentGravityZ), 基準値: \(referenceZ))")
//                     }
//                 }
//             }
             //いったんアウト
             // --- ここまで変更・追加 ---
             
             //ここから加速度判定
             // 現在の加速度の向きを判断 (1:プラス, -1:マイナス, 0:ほぼゼロ)
             let currentDirection: Int
             let deadZone = -0.003 // ほぼゼロと見なす非常に小さな範囲
             //小さい方の範囲
             
             if accelX > deadZone {
                 currentDirection = 1 // プラス方向
             } else if accelX < deadZone {
                 currentDirection = -1 // マイナス方向
             } else {
                 currentDirection = 0 // ニュートラル（静止）
             }
             
             // 「向きが変わった瞬間」だけ音を鳴らす
             // プラス方向に動き始めた瞬間
             if currentDirection == 1 && self.lastAccelerationDirection != 1 {
                 if self.audioPlayerA?.isPlaying == false {
                     self.audioPlayerB?.stop()
                     self.audioPlayerA?.play()
                     print("プラス方向の動きを検知: do_long_edit.wav")
                 }
             }
             // マイナス方向に動き始めた瞬間
             else if currentDirection == -1 && self.lastAccelerationDirection != -1 {
                 if self.audioPlayerB?.isPlaying == false {
                     self.audioPlayerA?.stop()
                     self.audioPlayerB?.play()
                     print("マイナス方向の動きを検知: fa_long_edit.wav")
                 }
             }
             
             // 最後に検知した向きを保存する
             self.lastAccelerationDirection = currentDirection
                //ここまでz加速度による判定
             
             
         }
     }

    override func didReceiveMemoryWarning() {
           super.didReceiveMemoryWarning()
           // Dispose of any resources that can be recreated.
       }

}

