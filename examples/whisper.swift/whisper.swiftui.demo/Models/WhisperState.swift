import Foundation
import SwiftUI
import AVFoundation
import onnxruntime_objc

enum FileError: Error {
    case fileNotFound(String)
}


@MainActor
class WhisperState: NSObject, ObservableObject/*, AVAudioRecorderDelegate*/ {
    @Published var isModelLoaded = false
    @Published var messageLog = ""
    @Published var canTranscribe = false
    @Published var isRecording = false
    
    private var whisperContext: WhisperContext?
    /*
    private let recorder = Recorder()
    private var recordedFile: URL? = nil
     */
    //private var audioPlayer: AVAudioPlayer?
    
    
    private var ortEnv : ORTEnv?
    private var ortSession: ORTSession?
    private let kThresholdProbability: Float = 0.80
    
    private var modelUrl: URL? {
        Bundle.main.url(forResource: "ggml-small", withExtension: "bin", subdirectory: "models")
    }
    
    private var sampleUrl: URL? {
        
        Bundle.main.url(forResource: "Mixdown_1min", withExtension: "wav", subdirectory: "samples")
        //Bundle.main.url(forResource: "h_and_y_1min_16k_mono", withExtension: "wav", subdirectory: "samples")
    }

    private var sample2Url: URL? {
        Bundle.main.url(forResource: "jfk", withExtension: "wav", subdirectory: "samples")
    }

    private var onnxUrl: URL? {
        Bundle.main.url(forResource: "embedding", withExtension: "onnx", subdirectory: "models")
    }
    

    private enum LoadError: Error {
        case couldNotLocateModel
    }
    
    override init()  {
        do {
            self.ortEnv =  try ORTEnv(loggingLevel: ORTLoggingLevel.warning)
            
            /*
            let libraryDirectory = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first
            let modelPath = libraryDirectory!.appendingPathComponent("embedding.onnx").path
            
            print(modelPath)
            
            if !FileManager.default.fileExists(atPath: modelPath) {
            }
             */
            let onnxUrl = Bundle.main.url(forResource: "embedding", withExtension: "onnx", subdirectory: "models")
            print(onnxUrl?.path())
            if !FileManager.default.fileExists(atPath: onnxUrl!.path()) {
                print("Not found")
            }else{
                print("Found  : " + onnxUrl!.absoluteString)
            }
            
            self.ortSession =  try ORTSession(env: ortEnv!, modelPath: onnxUrl!.path(), sessionOptions: nil)
        } catch {
            print(error.localizedDescription)
            //          messageLog += "\(error.localizedDescription)\n"
            self.ortEnv = nil
            self.ortSession = nil
        }

        super.init()

        do {
                        
            try loadModel()
            canTranscribe = true
        } catch {
            print(error.localizedDescription)
            //          messageLog += "\(error.localizedDescription)\n"
        }
    }
    
    private func loadModel() throws {
        messageLog += "Loading model...\n"
        if let modelUrl {
            whisperContext = try WhisperContext.createContext(path: modelUrl.path())
            messageLog += "Loaded model \(modelUrl.lastPathComponent)\n"
        } else {
            messageLog += "Could not locate model\n"
        }
    }
    
    func transcribeSample() async {
        if let sampleUrl {
            await transcribeAudio(sampleUrl)
        } else {
            messageLog += "Could not locate sample\n"
        }
    }
    
    private func embedding( fileUrl : URL , startSeconds: Double, endSeconds: Double) -> Array<Float> {
        do {
            
            let buffer =  loadAudioData(url:fileUrl, startSeconds:startSeconds, endSeconds:endSeconds)

            guard let floatChannelData = buffer!.floatChannelData else {
                throw FileError.fileNotFound("Failed to get float channel data.")
            }
                
            let wavFileData = Data(
                bytesNoCopy: floatChannelData[0],
                count: Int(buffer!.frameLength) * MemoryLayout<Float>.size,
                deallocator: .none
            )

            var stride : Int = MemoryLayout<Float>.stride
            var datanum : Int = wavFileData.count
            let count : NSNumber = datanum / stride  as NSNumber
            let inputShape: [NSNumber] = [1, 1, count]
            
            if ortSession != nil && ortEnv != nil{
                let input = try ORTValue(
                    tensorData: NSMutableData(data: wavFileData),
                    elementType: ORTTensorElementDataType.float,
                    shape: inputShape)
                
                let outputs = try ortSession!.run(
                    withInputs: ["input": input],
                    outputNames: ["output"],
                    runOptions: nil)
                
                if let output = outputs["output"]{
                    let outputData = try output.tensorData() as Data
                    let logits = outputData.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) in
                        let floatBuffer = buffer.bindMemory(to: Float.self)
                        let logits = Array(UnsafeBufferPointer(start: floatBuffer.baseAddress, count: outputData.count/MemoryLayout<Float>.stride))
                        //print(logits)
                        //return isUser(logits: logits)
                        return logits
                    }
                    return logits
                }else{
                    print("no output data")
                    return []
                }
            }
        }catch{
            print(error.localizedDescription)
            return []
        }
        return []
    }
    
    
    private func transcribeAudio(_ url: URL) async {
        if (!canTranscribe) {
            return
        }
        guard let whisperContext else {
            return
        }
        
        do {
            canTranscribe = false
            messageLog += "Reading wave samples...\n"
            let data = try readAudioSamples(url)
            /*
             */
            /*
            stopPlayback()
            try startPlayback(sample2Url!)
             */
            //try decodeWaveFile(url)

            
            messageLog += "Embedding data...\n"
            let embedding1 = embedding(fileUrl: sampleUrl!, startSeconds: 15, endSeconds: 20)
            //print(embedding1)
            let embedding2 = embedding(fileUrl: sampleUrl!, startSeconds: 5, endSeconds: 10)
            //print(embedding2)
            
            print("similarity")
            print(cdist(X:embedding1, Y:embedding2))

            
            messageLog += "Transcribing data...\n"
            await whisperContext.fullTranscribe(samples: data)
            let text = await whisperContext.getTranscription(embeddingFunc:embedding, url:url)
             
            messageLog += "Done: \(text)\n"
        } catch {
            print(error.localizedDescription)
            messageLog += "\(error.localizedDescription)\n"
        }
        
        canTranscribe = true
    }
    
    func loadAudioData(url: URL, startSeconds:Double, endSeconds:Double) -> AVAudioPCMBuffer? {
        let file: AVAudioFile
        do {
            file = try AVAudioFile(forReading: url)
        } catch {
            print("Error: \(error)")
            return nil
        }

        let format = AVAudioFormat(standardFormatWithSampleRate: file.fileFormat.sampleRate, channels: file.fileFormat.channelCount)

        
        let sampleRate = format!.sampleRate
        
        let startFrame = AVAudioFramePosition(startSeconds * sampleRate)
        let endFrame = AVAudioFramePosition(endSeconds * sampleRate)
        let frameCount = AVAudioFrameCount(endFrame - startFrame)
        
        file.framePosition = startFrame
        
        let buffer: AVAudioPCMBuffer
        do {
            buffer = AVAudioPCMBuffer(pcmFormat: format!, frameCapacity: frameCount)!
            try file.read(into: buffer, frameCount: frameCount)
        } catch {
            print("Error: \(error)")
            return nil
        }

        return buffer
    }
    
    private func getDataFromWavFile(fileUrl: URL,  startSeconds: Double, endSeconds: Double) throws -> (AVAudioBuffer, Data) {
        
        let buffer =  loadAudioData(url:fileUrl, startSeconds: startSeconds, endSeconds: endSeconds)
        /*
        let audioFile = try AVAudioFile(forReading: fileUrl)
        let format = audioFile.processingFormat
        let totalFrames = AVAudioFrameCount(audioFile.length)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalFrames) else {
            throw FileError.fileNotFound("Failed to create audio buffer.")
        }
        try audioFile.read(into: buffer)
         */
            
        guard let floatChannelData = buffer!.floatChannelData else {
            throw FileError.fileNotFound("Failed to get float channel data.")
        }
            
        let data = Data(
            bytesNoCopy: floatChannelData[0],
            count: Int(buffer!.frameLength) * MemoryLayout<Float>.size,
            deallocator: .none
        )
        return (buffer!, data)
         
    }

    
    private func readAudioSamples(_ url: URL) throws -> [Float] {
        /*
        stopPlayback()
        try startPlayback(url)
         */
        return try decodeWaveFile(url)
    }
    
    /*
    func toggleRecord() async {
        if isRecording {
            await recorder.stopRecording()
            isRecording = false
            if let recordedFile {
                await transcribeAudio(recordedFile)
            }
        } else {
            requestRecordPermission { granted in
                if granted {
                    Task {
                        do {
                            self.stopPlayback()
                            let file = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
                                .appending(path: "output.wav")
                            try await self.recorder.startRecording(toOutputFile: file, delegate: self)
                            print(file)
                            self.isRecording = true
                            self.recordedFile = file
                        } catch {
                            print(error.localizedDescription)
                            self.messageLog += "\(error.localizedDescription)\n"
                            self.isRecording = false
                        }
                    }
                }
            }
        }
    }
     */
    
    /*
    private func requestRecordPermission(response: @escaping (Bool) -> Void) {
#if os(macOS)
        response(true)
#else
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            response(granted)
        }
#endif
    }
     */
    
    /*
    private func startPlayback(_ url: URL) throws {
        audioPlayer = try AVAudioPlayer(contentsOf: url)
        audioPlayer?.play()
    }
    
    private func stopPlayback() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
     */
    
    // MARK: AVAudioRecorderDelegate
    /*
    nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        if let error {
            Task {
                await handleRecError(error)
            }
        }
    }
    
    private func handleRecError(_ error: Error) {
        print(error.localizedDescription)
        messageLog += "\(error.localizedDescription)\n"
        isRecording = false
    }
    
    nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        Task {
            await onDidFinishRecording()
        }
    }
    
    private func onDidFinishRecording() {
        isRecording = false
    }
     */
}
