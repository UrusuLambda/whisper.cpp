import SwiftUI

class DownloadManager: NSObject, ObservableObject, URLSessionDownloadDelegate {
    @Published var downloadData = false
    @Published var downloadStatus: String = "ダウンロードを開始してください"
    @Published var progress: Double = 0.0

    
    var callback : ((URL)->Void)? = nil
    var filename : String = ""
    var progressCallback : ((Double)->Void)? = nil

    lazy var urlSession: URLSession = {
        let config = URLSessionConfiguration.default
        return URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }()

    func startDownload(from urlString: String) -> Bool {
        guard let url = URL(string: urlString) else {
            downloadStatus = "無効なURLです"
            return false
        }

        filename = url.lastPathComponent
        downloadStatus = "ダウンロード中..."
        let downloadTask = urlSession.downloadTask(with: url)
        downloadTask.resume()
        
        return true
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        do {
            let data = try Data(contentsOf: location)
            DispatchQueue.main.async {
                self.downloadData = true
                self.downloadStatus = "ダウンロードが完了しました"

                let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                let destinationURL = documentsDirectory.appendingPathComponent(self.filename)
                do {
                    print("from")
                    print(location)
                    print("to")
                    print(destinationURL)

                    try data.write(to: destinationURL)
                    self.callback?(destinationURL)
                    print("File moved successfully!")
                } catch {
                    print("Error moving file: \(error)")
                }

            }
        } catch {
            DispatchQueue.main.async {
                self.downloadStatus = "ファイルの読み込みに失敗しました"
            }
        }
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        DispatchQueue.main.async {
            self.progress = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
            self.progressCallback?(self.progress)
        }
    }
}

struct DownloaderView: View {
    @ObservedObject var downloadManager = DownloadManager()

    var body: some View {
        VStack {
            if downloadManager.downloadData {
                Text("Done")
            } else {
                Text(downloadManager.downloadStatus)
                ProgressView(value: downloadManager.progress, total: 1.0)
                Button("ダウンロード開始") {
                    downloadManager.startDownload(from: "https://github.com/VOICEVOX/voicevox_fat_resource/raw/main/core/model/1.vvm")
                }
            }
        }
    }
}
