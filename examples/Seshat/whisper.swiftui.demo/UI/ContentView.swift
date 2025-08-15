import SwiftUI
import AVFoundation
import UIKit
import AVKit
import RevenueCat

import voicevox_core

struct CodableColor: Codable {
    var red: CGFloat = 0.0
    var green: CGFloat = 0.0
    var blue: CGFloat = 0.0
    var alpha: CGFloat = 1.0

    var uiColor: UIColor {
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
    
    mutating func setColor( auiColor : UIColor) -> Void {
        auiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    }

    init(uiColor: UIColor) {
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let colorData = try container.decode(String.self)
        let color = UIColor(ciColor: CIColor(string: colorData))
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        let ciColor = CIColor(color: uiColor)
        try container.encode(ciColor.stringRepresentation)
    }
}


struct Speaker : Codable{
    var image : URL?
    var x : CGFloat = 0.0
    var y : CGFloat = 0.0
    var movieX : CGFloat = 0.0
    var movieY : CGFloat = 0.0
    var name = ""
    var styleId : Int = 5
}

struct MovieSetting : Codable{
    var width = 1024
    var height = 720
    var speakerImageScale = 0.5
    var speakerImageSize = 100.0
    var textX = 100.0
    var textY = 100.0
    var textW = 400.0
    var textH = 50.0
    var fontSize = 36
    var bgColor = CodableColor(uiColor: UIColor.white)
    var bgImage : URL?
    var fontStrokeWidth = 10.0
    var fontStrokeColor = CodableColor(uiColor: UIColor(red:30/255, green:36/255, blue:49/255, alpha:1))
    var toggleAlphe = true
    var showSpeakerName = true
    var knowSpeakersNum = true
    var useCharacterVoice = false
    var languageSpoken = "ja"
    var speakersNum = 2
    var speakers:[Speaker] = []
    var totalTime = 5.0
    var transcriptions: [TranscriptionData] = []
    var colors: [CodableColor] = [
        CodableColor(uiColor: UIColor(red:255/255, green:140/255, blue:140/255, alpha:1)),
        CodableColor(uiColor: UIColor(red:140/255, green: 255/255, blue:151/255, alpha:1)),
        CodableColor(uiColor: UIColor(red:255/255, green: 243/255, blue:140/255, alpha:1)),
        CodableColor(uiColor: UIColor(red:140/255, green: 207/255, blue:255/255, alpha:1)),
        CodableColor(uiColor: UIColor(red:213/255, green: 140/255, blue:255/255, alpha:1)),
        CodableColor(uiColor: UIColor(red:255/255, green: 140/255, blue:226/255, alpha:1)),
        CodableColor(uiColor: UIColor(red:255/255, green: 140/255, blue:226/255, alpha:1)),
        CodableColor(uiColor: UIColor(red: 203/255, green: 255/255, blue:140/255, alpha:1)),
        CodableColor(uiColor: UIColor(red: 255/255, green: 188/255, blue:140/255, alpha:1)),
    ]
}

func isFileExistsInDocument(filename:String) -> Bool{
    let fileManager = FileManager.default
    let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    let fileURL = documentsURL.appendingPathComponent(filename)
    
    if FileManager.default.fileExists(atPath: fileURL.path){
        return true
    }else{
        return false
    }
}

func saveProject(movieSetting: MovieSetting, project:Project) -> Void {
    saveProjectSetting(project: project)
    saveEditSetting(movieSetting: movieSetting, projectName: project.projectName)
}

func saveProjectSetting(project: Project) -> Void {
    let encoder = JSONEncoder()
    if let encodedData = try? encoder.encode(project) {
        if let jsonString = String(data: encodedData, encoding: .utf8) {
            do {
                let url = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("\(project.projectName).proj")
                print(" project setting : " + url.absoluteString)
                try jsonString.write(to: url, atomically: true, encoding: .utf8)
            } catch {
                print("Failed to write JSON data: \(error.localizedDescription)")
            }
        }
    }
}

func loadProjectSetting(projectName: String) -> Project? {
    let decoder = JSONDecoder()
    do {
        let url = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("\(projectName).proj")
        let data = try Data(contentsOf: url)
        let project = try decoder.decode(Project.self, from: data)
        return project
    } catch {
        print("Failed to load JSON data: \(error.localizedDescription)")
    }
    return nil
}

func saveEditSetting(movieSetting: MovieSetting, projectName: String) -> Void {
    let encoder = JSONEncoder()
    if let encodedData = try? encoder.encode(movieSetting) {
        if let jsonString = String(data: encodedData, encoding: .utf8) {
            do {
                let url = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("\(projectName)_editor.json")
                print(" editor setting : " + url.absoluteString)
                try jsonString.write(to: url, atomically: true, encoding: .utf8)
            } catch {
                print("Failed to write JSON data: \(error.localizedDescription)")
            }
        }
    }
}

func loadEditSetting(projectName: String) -> MovieSetting? {
    let decoder = JSONDecoder()
    do {
        let url = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("\(projectName)_editor.json")
        let data = try Data(contentsOf: url)
        let movieSetting = try decoder.decode(MovieSetting.self, from: data)
        return movieSetting
    } catch {
        print("Failed to load JSON data: \(error.localizedDescription)")
    }
    return nil
}

func convertTo16kHzWav(inputURL: URL, outputURL: URL) {
    let audioFile = try! AVAudioFile(forReading: inputURL)
    
    let format = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 16000, channels: 1, interleaved: true)!
    
    var outputAudioFile : AVAudioFile? = nil
    do {
        outputAudioFile = try AVAudioFile(forWriting: outputURL, settings: format.settings, commonFormat: format.commonFormat, interleaved: format.isInterleaved)
    }catch{
        print("Error opening to file: \(error)")

    }
    
    let audioFileBuffer = AVAudioPCMBuffer(pcmFormat: audioFile.processingFormat, frameCapacity: AVAudioFrameCount(audioFile.length))!
    
    do {
        try audioFile.read(into: audioFileBuffer)
    } catch {
        print("Error writing to file: \(error)")
    }
    
    let converter = AVAudioConverter(from: audioFile.processingFormat, to: format)!
    
    
    let conversionRatio =  Float(format.sampleRate) / Float(audioFileBuffer.format.sampleRate)
    let newLength = Float(audioFile.length) * conversionRatio
    
    let newBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(newLength))!
    
    let inputBlock: AVAudioConverterInputBlock = { inNumPackets, outStatus in
        outStatus.pointee = AVAudioConverterInputStatus.haveData
        return audioFileBuffer
    }

    var error: NSError?
    converter.convert(to: newBuffer, error: &error, withInputFrom: inputBlock)

    if let error = error {
        print("Conversion error: \(error)")
    } else {
        do {
            try outputAudioFile!.write(from: newBuffer)
        } catch {
            print("Error writing to file: \(error)")
        }
    }
}

func timeString(duration: Int) -> String {
    let hours = Int(duration) / 3600
    let minutes = Int(duration) / 60 % 60
    let seconds = Int(duration) % 60
    if hours > 0 {
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    } else {
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

func createTextLayer(string: String, frame: CGRect) -> CATextLayer {
    let textLayer = CATextLayer()
    textLayer.frame = frame
    textLayer.string = string
    textLayer.fontSize = 24
    textLayer.alignmentMode = .center
    textLayer.foregroundColor = UIColor.white.cgColor
    return textLayer
}


extension UIImage {
    convenience init(color: UIColor, size: CGSize) {
        UIGraphicsBeginImageContext(size)
        color.setFill()
        let context = UIGraphicsGetCurrentContext()!
        context.fill(CGRect(origin: CGPoint.zero, size: size))
        let image = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()

        self.init(data: image.pngData()!)!
    }
}


func createBackgroundImage(width: Int, height: Int, bgColor: UIColor, bgImage: String?) -> UIImage {
    let size = CGSize(width: width, height: height)
    let rect = CGRect(origin: .zero, size: size)

    UIGraphicsBeginImageContext(size)
    let context = UIGraphicsGetCurrentContext()

    // Draw a rectangle with the specified color
    context?.setFillColor(bgColor.cgColor)
    context?.fill(rect)

    if let bgImage = bgImage, let image = UIImage(contentsOfFile: bgImage), let cgImage = image.cgImage  {
        context?.saveGState() // Save the current state

        let aspectRatio = image.size.width / image.size.height
        var drawRect = rect

        if aspectRatio < 1 { // Image is wider than the rect
            drawRect.size.height = rect.width / aspectRatio
            drawRect.origin.y = (rect.height - drawRect.height) / 2
        } else { // Image is taller than the rect
            drawRect.size.width = rect.height * aspectRatio
            drawRect.origin.x = (rect.width - drawRect.width) / 2
        }

        //image.draw(in: drawRect)
        context?.translateBy(x: 0, y: CGFloat(height))
        context?.scaleBy(x: 1.0, y: -1.0)
        context?.draw(cgImage, in: drawRect)

        context?.restoreGState() // Restore the state
    }

    let img = UIGraphicsGetImageFromCurrentImageContext()
    UIGraphicsEndImageContext()

    return img!
}


func drawTextOnContext(context: CGContext?, outputSize: CGSize, texts: [(String, ClosedRange<Double>, CodableColor, Int)], movieSetting:MovieSetting, i: Int) {
    
    context?.saveGState() // save the current graphics state
    
    // set the text color
    //context?.setFillColor(UIColor.black.cgColor)
    
    // set the font
    let fontSize : CGFloat = CGFloat( Int(movieSetting.fontSize))
    let font = UIFont(name:"Helvetica-Bold", size:fontSize)
    
    // create attributed string
    var textDisplay = ""
    var colorDisplay : UIColor = UIColor.red
    var speakerIndex = -1
    for (text, range, color, voiceIndex) in texts {
        if range.contains(Double(i)) {
            textDisplay = text
            colorDisplay = color.uiColor
            speakerIndex = voiceIndex
            break
        }
    }
    
    let paragraphStyle = NSMutableParagraphStyle()
    paragraphStyle.alignment = .left
    paragraphStyle.lineBreakMode = .byCharWrapping // Add this line

    let attributes = [
        NSAttributedString.Key.font: font,
        NSAttributedString.Key.foregroundColor: colorDisplay.cgColor,
        NSAttributedString.Key.paragraphStyle: paragraphStyle,
        //NSAttributedString.Key.strokeColor : UIColor.black.cgColor,
        //NSAttributedString.Key.strokeWidth : -5.0,
    ] as [NSAttributedString.Key : Any]
    
    context?.setFillColor(colorDisplay.cgColor)
    
    let attributedString = NSAttributedString(string: textDisplay, attributes: attributes)
    
    context?.textMatrix = CGAffineTransform.identity
    context?.translateBy(x: 0, y: CGFloat(outputSize.height))
    context?.scaleBy(x: 1.0, y: -1.0)
    
    // create a path
    let path = CGMutablePath()
    let width = movieSetting.textW
    let height = movieSetting.textH
    let textX = movieSetting.textX - width/2
    let textY = outputSize.height - (movieSetting.textY + height/2)
    
    path.addRect(CGRect(x: textX, y: textY, width:width , height: height))
    
    // create a framesetter
    let framesetter = CTFramesetterCreateWithAttributedString(attributedString)
    
    // create a frame
    let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: 0, length: attributedString.length), path, nil)
    
    // set the stroke color
    context?.setStrokeColor(movieSetting.fontStrokeColor.uiColor.cgColor)
    
    // set the line width
    context?.setLineWidth(movieSetting.fontStrokeWidth)
    
    // set the line join style
    context?.setLineJoin(.round)
    
    // set the text drawing mode to stroke
    context?.setTextDrawingMode(.stroke)
    
    // draw the frame
    CTFrameDraw(frame, context!)
    
    // set the fill color
    context?.setFillColor(colorDisplay.cgColor) // Set this to your desired fill color

    // set the text drawing mode to fill
    context?.setTextDrawingMode(.fill)

    // draw the frame
    CTFrameDraw(frame, context!)
    
    if movieSetting.showSpeakerName && speakerIndex >= 0 {
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .left
        //paragraphStyle.lineBreakMode = .byCharWrapping // Add this line

        let attributes = [
            NSAttributedString.Key.font: font,
            NSAttributedString.Key.foregroundColor: colorDisplay.cgColor,
            NSAttributedString.Key.paragraphStyle: paragraphStyle,
            //NSAttributedString.Key.strokeColor : UIColor.black.cgColor,
            //NSAttributedString.Key.strokeWidth : -5.0,
        ] as [NSAttributedString.Key : Any]
        
        let speakerPath = CGMutablePath()
        let speakerHeight: CGFloat = 50.0
        let speakerY = outputSize.height - (movieSetting.textY  - speakerHeight * 2)//カッコの中を小さくするほど、上に上がっていく
        speakerPath.addRect(CGRect(x: textX, y: speakerY, width:width , height: speakerHeight))
        
        // create a framesetter
        let speaker = speakerIndex < movieSetting.speakers.count ? movieSetting.speakers[speakerIndex].name : ""
        let speakerName = NSAttributedString(string: speaker, attributes: attributes)
        let speakerFramesetter = CTFramesetterCreateWithAttributedString(speakerName)
        
        // create a frame
        let speakerFrame = CTFramesetterCreateFrame(speakerFramesetter, CFRange(location: 0, length: speakerName.length), speakerPath, nil)
        
        // set the fill color
        context?.setFillColor(colorDisplay.cgColor) // Set this to your desired fill color
        
        // set the text drawing mode to fill
        context?.setTextDrawingMode(.fill)
        
        // draw the frame
        CTFrameDraw(speakerFrame, context!)
    }
    
    context?.restoreGState() // restore the graphics state
}


func drawImageOnContext(context: CGContext?, movieSetting : MovieSetting, outputSize: CGSize, cgImage: CGImage?, imageRect: CGRect, isSpeaker:Bool) {
    if let cgImage = cgImage {
        
        var alpha = 1.0
        
        if movieSetting.toggleAlphe{
            if isSpeaker {
                alpha = 1
            }else{
                alpha = 0.5
            }
        }
        
        context?.saveGState() // Save the current state
        context?.setAlpha(alpha) // Set the alpha to 0.5

        context?.translateBy(x: 0, y: CGFloat(outputSize.height))
        context?.scaleBy(x: 1.0, y: -1.0)
        
        //context?.scaleBy(x: 1.0, y: -1.0)
        //context?.translateBy(x: 0, y: -imageRect.height)
        
        //let radius = 0.0
        //let circlePath = UIBezierPath(roundedRect: imageRect, cornerRadius: radius)
        
        context?.draw(cgImage, in: imageRect)
        context?.restoreGState() // Restore the state
    }
}


func drawCircularImageOnContext(context: CGContext?, movieSetting : MovieSetting, outputSize: CGSize, cgImage: CGImage?, imageRect: CGRect, isSpeaker:Bool) {
    if let cgImage = cgImage {
        
        var alpha = 1.0
        
        if movieSetting.toggleAlphe{
            if isSpeaker {
                alpha = 1
            }else{
                alpha = 0.5
            }
        }
        
        context?.saveGState() // Save the current state
        context?.setAlpha(alpha) // Set the alpha to 0.5

        context?.translateBy(x: 0, y: CGFloat(outputSize.height))
        context?.scaleBy(x: 1.0, y: -1.0)

        let radius = min(imageRect.width, imageRect.height) / 2
        let circlePath = UIBezierPath(roundedRect: imageRect, cornerRadius: radius)
        
        // Add the clipping path to the context
        context?.addPath(circlePath.cgPath)
        context?.clip()
        
        //context?.scaleBy(x: 1.0, y: -1.0)
        //context?.translateBy(x: 0, y: -imageRect.height)
        
        context?.draw(cgImage, in: imageRect)
        context?.restoreGState() // Restore the state
    }
}

func drawCircleOnContext(context: CGContext?, center: CGPoint, radius: CGFloat, color: UIColor, isSpeaker:Bool) {
    context?.saveGState() // Save the current state

    // Set the fill color
    if isSpeaker {
        context?.setFillColor(color.cgColor)
    }else{
        context?.setFillColor(color.withAlphaComponent(0.5).cgColor)
    }

    // Create a path for the circle
    let circlePath = UIBezierPath(arcCenter: center, radius: radius, startAngle: 0, endAngle: CGFloat(2 * Double.pi), clockwise: true)

    // Add the circle path to the context
    context?.addPath(circlePath.cgPath)

    // Fill the circle
    context?.fillPath()

    context?.restoreGState() // Restore the state
}

func tintedImageUsingColor(image: UIImage, color: UIColor) -> UIImage? {
    let imageSize = image.size
    let imageScale = image.scale
    let contextBounds = CGRect(origin: CGPoint.zero, size: imageSize)

    UIGraphicsBeginImageContextWithOptions(imageSize, false, imageScale)
    let context = UIGraphicsGetCurrentContext()

    // Flip the context vertically
    context?.scaleBy(x: 1.0, y: -1.0)
    context?.translateBy(x: 0, y: -imageSize.height)

    // Draw the image with the template mode
    context?.clip(to: contextBounds, mask: image.cgImage!)
    color.setFill()
    context?.fill(contextBounds)

    // Get the new image
    let tintedImage = UIGraphicsGetImageFromCurrentImageContext()
    UIGraphicsEndImageContext()

    return tintedImage
}

func drawSystemImageOnContext(context: CGContext?, systemName: String, outputSize: CGSize, color: UIColor, rect: CGRect, isSpeaker:Bool) {

    // Create a template image from the system image
    /*
    let image = UIImage(systemName: systemName)?.withTintColor(color, renderingMode: .alwaysTemplate)
    if let cgImage = image?.cgImage{*/
    if let image = UIImage(systemName: systemName), let tintedImage = tintedImageUsingColor(image: image, color: color) {
        if let cgImage = tintedImage.cgImage {
            context?.saveGState() // Save the current state
            
            context?.setFillColor(color.cgColor)
            
            // Set the fill color
            if isSpeaker {
                context?.setAlpha(1) // Set the alpha to 0.5
            }else{
                context?.setAlpha(0.5) // Set the alpha to 0.5
            }
            
            context?.translateBy(x: 0, y: CGFloat(outputSize.height))
            context?.scaleBy(x: 1.0, y: -1.0)
            
            context?.draw(cgImage, in: rect)
            context?.restoreGState() // Restore the state
        }
    }
}


func addAudioToMovie(videoUrl: URL, audioUrl: URL, outputUrl: URL, progressCallback:@escaping (Double, String)->Void,finishedCallback:@escaping (URL)->(Void)) throws {
    // Create AVMutableComposition
    let mixComposition = AVMutableComposition()
    progressCallback(0.0, String(localized:"Finalizing Movie..."))
    
    // Create video and audio tracks in composition
    let videoTrack = mixComposition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)
    let audioTrack = mixComposition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
    
    // Add video and audio to tracks
    print(videoUrl)
    let videoAsset = AVURLAsset(url: videoUrl)
    print(audioUrl)
    let audioAsset = AVURLAsset(url: audioUrl)
    try videoTrack?.insertTimeRange(CMTimeRangeMake(start: .zero, duration: videoAsset.duration), of: videoAsset.tracks(withMediaType: .video)[0], at: .zero)
    try audioTrack?.insertTimeRange(CMTimeRangeMake(start: .zero, duration: videoAsset.duration), of: audioAsset.tracks(withMediaType: .audio)[0], at: .zero)
    
    // Create exporter
    print(outputUrl)
    let exporter = AVAssetExportSession(asset: mixComposition, presetName: AVAssetExportPresetHighestQuality)
    exporter?.outputURL = outputUrl
    exporter?.outputFileType = .mp4
    
    let timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
        if let exporter = exporter {
            print("Export progress: \(exporter.progress ?? 0)")
            // Update your UI with the progress here
            
            progressCallback(Double(exporter.progress), String(localized:"Finalizing Movie..."))
        }
    }
    
    
    // Export the video
    exporter?.exportAsynchronously(completionHandler: {
        timer.invalidate()
        switch exporter?.status {
        case .completed:
            progressCallback(1.0, String(localized:"Finalizing Movie..."))
            print("Export complete")
            finishedCallback(outputUrl)
        case .failed:
            print("Export failed: \(String(describing: exporter?.error))")
        case .cancelled:
            print("Export cancelled")
        default:
            print("Export default")
        }
    })
}

func createMovieFromImage(filename : URL, image: UIImage, duration: Int, movieSetting:MovieSetting, progressCallback:@escaping (Double, String)->Void, audioUrl: URL?, finishedCallback:@escaping (URL)->Void, premium:Bool)
{
    let outputSize = image.size //CGSize(width: 720, height: 1280) // Set the video size
    let tmpOutputFilename = URL(fileURLWithPath: NSTemporaryDirectory() + "output_without_audio.mp4") // Output file path

    if FileManager.default.fileExists(atPath: tmpOutputFilename.path){
        do {
            try FileManager.default.removeItem(at: tmpOutputFilename)
            print("File removed successfully")
        } catch {
            print("Failed to remove file: \(error)")
        }
    }
    
    print(tmpOutputFilename)
    
    let assetWriter = try! AVAssetWriter(outputURL: tmpOutputFilename, fileType: .mp4)

    let outputSettings: [String: Any] = [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: outputSize.width,
        AVVideoHeightKey: outputSize.height
    ]

    let assetWriterInput = AVAssetWriterInput(mediaType: .video, outputSettings: outputSettings)

    let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: assetWriterInput, sourcePixelBufferAttributes: nil)

    assetWriter.add(assetWriterInput)

    assetWriter.startWriting()
    assetWriter.startSession(atSourceTime: .zero)

    let imageSize = movieSetting.speakerImageSize

    //let textOverlayLayer = createTextOverlay(for: image, text: "Hello World", fontSize: 36)
    //let texts = [("Hello", 0...1.5, UIColor.red), ("World", 1.5...3, UIColor.yellow), ("Yeah", 3...5, UIColor.white)]

    var texts: [(String, ClosedRange<Double>, CodableColor, Int)] = []

    // WhisperStateのtranscriptionDatasからtextsへデータを移す
    for data in movieSetting.transcriptions {
        let range = Double(data.startTimeFloat)...Double(data.endTimeFloat)
        let color = movieSetting.colors[data.voiceIndex % movieSetting.colors.count]
        let textData = (data.text, range, color, data.voiceIndex)
        texts.append(textData)
    }
    
    let speakers = movieSetting.speakers
    
    var images :[CGImage?] = []
    var imageRects : [CGRect] = []
    
    var circles : [CGPoint] = []
    var circleColors : [UIColor] = []
    var circleRects : [CGRect] = []
    let radius = CGFloat(imageSize/2)
        
    
    var imageIndices : [Int] = []
    var circleIndices : [Int] = []

    for (index, speaker) in movieSetting.speakers.enumerated() {
        if let imagePath = speaker.image {
            let image = UIImage(contentsOfFile: imagePath.path)
            
            if let uiImage = image {
                imageIndices.append(index)
                images.append(uiImage.cgImage!)
                imageRects.append( CGRect(x: speaker.movieX - CGFloat(imageSize/2), y: CGFloat(movieSetting.height) - (speaker.movieY + CGFloat(imageSize/2)), width: CGFloat(imageSize), height: CGFloat(imageSize)))
            }
        }else{
            circleIndices.append(index)

            circles.append(CGPoint(x:speaker.movieX, y:speaker.movieY))
            circleColors.append(movieSetting.colors[index].uiColor)
            circleRects.append(CGRect(x: speaker.movieX - CGFloat(imageSize*0.5/2), y: CGFloat(movieSetting.height) - (speaker.movieY + CGFloat(imageSize*0.5/2)), width: CGFloat(imageSize*0.5), height: CGFloat(imageSize*0.5)))
        }
    }
    
    var maxDuration = duration
    
    if(!premium){
        maxDuration = min(MAX_DURATION, duration)
    }
    
    for i in 0..<maxDuration {
        autoreleasepool {
            
            progressCallback(Double(i)/Double(maxDuration), String(localized: "Generating Videos..."))
            
            let pixelBuffer = createPixelBufferFromImage(image: image, size: outputSize)
            if let pixelBuffer = pixelBuffer{
                
                let presentationTime = CMTimeMake(value: Int64(i), timescale: 1)
                while !adaptor.assetWriterInput.isReadyForMoreMediaData { usleep(10) }


                CVPixelBufferLockBaseAddress(pixelBuffer, CVPixelBufferLockFlags(rawValue: 0))
                let pixelData = CVPixelBufferGetBaseAddress(pixelBuffer)
                
                let rgbColorSpace = CGColorSpaceCreateDeviceRGB()
                let context = CGContext(data: pixelData, width: Int(outputSize.width), height: Int(outputSize.height), bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(pixelBuffer), space: rgbColorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue)
                
                context?.scaleBy(x: 1.0, y: -1.0) // Flip the context vertically
                context?.translateBy(x: 0, y: -outputSize.height) // Move the context back to its original position
                
                
                for (index, image) in images.enumerated() {
                    var isSpeaker = false
                    for (text, range, color, voiceIndex) in texts {
                        if range.contains(Double(i)) {
                            if imageIndices[index] == voiceIndex{
                                isSpeaker = true
                            }
                            break
                        }
                    }

                    let imageRect = imageRects[index]
                    drawCircularImageOnContext(context: context, movieSetting: movieSetting, outputSize: outputSize, cgImage: image, imageRect: imageRect, isSpeaker: isSpeaker)
                }
                
                for (index, circle) in circles.enumerated()
                {
                    var isSpeaker = false
                    for (text, range, color, voiceIndex) in texts {
                        if range.contains(Double(i)) {
                            if circleIndices[index] == voiceIndex{
                                isSpeaker = true
                            }
                            break
                        }
                    }

                    drawCircleOnContext(context: context, center: circle, radius: radius, color: circleColors[index], isSpeaker: isSpeaker)
                    drawSystemImageOnContext(context: context, systemName: "person.fill", outputSize:outputSize, color: UIColor.white, rect: circleRects[index], isSpeaker: isSpeaker)
                }

                /*
                drawCircularImageOnContext(context: context, movieSetting: movieSetting, outputSize: outputSize, cgImage: images[0], imageRect: imageRects[0], speaker:0, texts: texts, i: i)
                drawCircularImageOnContext(context: context, movieSetting: movieSetting, outputSize: outputSize, cgImage: images[1], imageRect: imageRects[1], speaker:1, texts: texts, i: i)
                 */

                drawTextOnContext(context: context, outputSize: outputSize, texts: texts, movieSetting:movieSetting, i: i)

                /*
                UIGraphicsPushContext(context!)
                textLayer.render(in: context!)
                UIGraphicsPopContext()
                 */
                
                CVPixelBufferUnlockBaseAddress(pixelBuffer, CVPixelBufferLockFlags(rawValue: 0))
                
                adaptor.append(pixelBuffer, withPresentationTime: presentationTime)
            }
        }
    }

    assetWriterInput.markAsFinished()
    
    print("OutputFile")
    print(tmpOutputFilename)
    assetWriter.finishWriting (completionHandler: {
        if assetWriter.status == .completed {
            print("Writing completed")
            // Perform your action here
            if let audioUrl = audioUrl{
                let outputWithAudioUrl = filename
                do{
                    try addAudioToMovie(videoUrl: tmpOutputFilename, audioUrl: audioUrl, outputUrl: outputWithAudioUrl,progressCallback:progressCallback,  finishedCallback:finishedCallback)
                } catch {
                    print("An error occurred: \(error)")
                }
            }
        } else if assetWriter.status == .failed {
            print("Asset Writer Failed")
        }
    })
    
}

func createPixelBufferFromImage(image: UIImage, size: CGSize) -> CVPixelBuffer? {
    let attrs = [kCVPixelBufferCGImageCompatibilityKey: kCFBooleanTrue, kCVPixelBufferCGBitmapContextCompatibilityKey: kCFBooleanTrue] as CFDictionary
    var pixelBuffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(kCFAllocatorDefault, Int(size.width), Int(size.height), kCVPixelFormatType_32ARGB, attrs, &pixelBuffer)
    guard status == kCVReturnSuccess else { return nil }

    CVPixelBufferLockBaseAddress(pixelBuffer!, CVPixelBufferLockFlags(rawValue: 0))
    let pixelData = CVPixelBufferGetBaseAddress(pixelBuffer!)

    let rgbColorSpace = CGColorSpaceCreateDeviceRGB()
    let context = CGContext(data: pixelData, width: Int(size.width), height: Int(size.height), bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(pixelBuffer!), space: rgbColorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)

    context?.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: image.size.width, height: image.size.height))

    CVPixelBufferUnlockBaseAddress(pixelBuffer!, CVPixelBufferLockFlags(rawValue: 0))

    return pixelBuffer!
}



func createNewAudioFile(voiceVoxManager:VoiceVoxManager, movieSetting:MovieSetting, fileURL : URL, image: UIImage, duration: Int, progressCallback:@escaping (Double, String)->Void, finishedCallback:@escaping (URL)->Void, premium:Bool)
{
    print("Start create new audio File")
    
    let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    let temporaryDirectory = URL(fileURLWithPath: NSTemporaryDirectory())

    let exportURL = temporaryDirectory.appendingPathComponent("combined_audio.m4a")
    
    if FileManager.default.fileExists(atPath: exportURL.path){
        do {
            try FileManager.default.removeItem(at: exportURL)
            print("File removed successfully")
        } catch {
            print("Failed to remove file: \(error)")
        }
    }
    
    var composition = AVMutableComposition()
    
    let silenceFile = Bundle.main.url(forResource: "silence", withExtension: "wav", subdirectory: "silence")
    print(silenceFile)
    let silenceAsset = AVURLAsset(url: silenceFile!)
    let silenceTrack = silenceAsset.tracks(withMediaType: AVMediaType.audio).first
    
    
    var counter = 0

    let allCount = movieSetting.transcriptions.count
    progressCallback(Double(0) / Double(allCount), String(localized:"Generating Character Voices..."))

    var movieSettingCharacter = movieSetting
    
    var maxDuration = duration
    
    if(!premium){
        maxDuration = min(MAX_DURATION, duration)
    }

    for (index, transcription) in movieSetting.transcriptions.enumerated() {
        progressCallback(Double(counter+1) / Double(allCount), String(localized:"Generating Character Voices..."))
        let tmpfilename = "audio_\(counter).wav"
        voiceVoxManager.talk(speech: transcription.text, styleId:VoicevoxStyleId(movieSetting.speakers[transcription.voiceIndex].styleId), filename:tmpfilename)
        let filePath = temporaryDirectory.appendingPathComponent(tmpfilename)
        
        print(transcription.text)
        print(tmpfilename)
        
        let asset = AVURLAsset(url: filePath)
        
        let track = asset.tracks(withMediaType: AVMediaType.audio).first
        
        movieSettingCharacter.transcriptions[index].startTimeFloat = Float(track!.timeRange.start.seconds) + Float((composition.duration.seconds))
        print(movieSettingCharacter.transcriptions[index].startTimeFloat)

        let compositionTrack = composition.addMutableTrack(withMediaType: AVMediaType.audio, preferredTrackID: kCMPersistentTrackID_Invalid)
        
        do {
            try compositionTrack?.insertTimeRange(track!.timeRange, of: track!, at: composition.duration)
            try compositionTrack?.insertTimeRange(silenceTrack!.timeRange, of: silenceTrack!, at: composition.duration)
        } catch {
            print("Error: \(error)")
            return
        }
        movieSettingCharacter.transcriptions[index].endTimeFloat = Float((composition.duration.seconds))
        print( movieSettingCharacter.transcriptions[index].endTimeFloat )
        
        if  !premium && movieSettingCharacter.transcriptions[index].endTimeFloat + 10 > Float(maxDuration){
            break
        }

        counter += 1
    }
    print("End of Loops")
    progressCallback(Double(1.0), String(localized:"Generating Character Voices..."))

    movieSettingCharacter.totalTime = Double(composition.duration.seconds)
    let movieSettingFixed = movieSettingCharacter

    if let exportSession = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetAppleM4A) {
        exportSession.outputURL = exportURL
        exportSession.outputFileType = AVFileType.m4a
        
        exportSession.exportAsynchronously {
            switch exportSession.status {
            case .completed:
                print("End of concatenating")
                Task.detached{
                    createMovieFromImage(filename:fileURL, image: image, duration: Int(movieSettingFixed.totalTime), movieSetting:movieSettingFixed, progressCallback:progressCallback, audioUrl: exportURL,
                                               finishedCallback: finishedCallback, premium: premium)
                }
                print("Export completed")
            case .failed:
                print("Export failed")
                //print("Error exporting combined audio: \(error.localizedDescription)")
                //print(error)
                
            case .cancelled:
                print("Export cancelled")
            default:
                break
            }
        }
    }
}


struct VideoCreateViewer: View {
    @EnvironmentObject var voiceVoxManager : VoiceVoxManager
    @State private var player: AVPlayer?
    @State private var playing = false
    
    @Binding var movieSetting : MovieSetting
    @State var whisperState : WhisperState
    @Binding var project : Project
    
    @State private var progress = 0.0
    @State private var progressStatus = ""
    
    @Binding var startCreateVideo : Bool
    @State private var generating = false
    
    @Binding var audioFile :URL?
    
    @AppStorage("premium") var premium = false
    
    func progressCallback (value:Double, prgoressString : String) {
        DispatchQueue.main.async {
            progress = value
            progressStatus = prgoressString
        }
    }
    
    func finishedCallback (outputURL : URL){
        if FileManager.default.fileExists(atPath: outputURL.path(percentEncoded: false)) {
            print("ファイルが存在します")
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                DispatchQueue.main.async {
                    self.player = AVPlayer(url: outputURL)
                }
            }
        } else {
            print(outputURL.absoluteString)
            print("ファイルが存在しません")
        }
        
        self.generating = false
    }
    
    func generateMovie(){
        generating = true
        
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsURL.appendingPathComponent(project.videoFilename)
        
        if project.videoFilename.isEmpty {
            progress = 0.0
            progressStatus = String(localized:"ファイル名称が空です。Project設定を見直してください")
            return
        }else{
            if FileManager.default.fileExists(atPath: fileURL.path){
                do {
                    try FileManager.default.removeItem(at: fileURL)
                    print("File removed successfully")
                } catch {
                    print("Failed to remove file: \(error)")
                }
            }
        }

        Task{
            movieSetting.transcriptions = await whisperState.transcrptionDatas
            
            let image = createBackgroundImage(width: movieSetting.width, height: movieSetting.height, bgColor:movieSetting.bgColor.uiColor, bgImage: movieSetting.bgImage?.path)
            
            //let image = createRedImage(width: movieSetting.width, height: movieSetting.height, bgColor:movieSetting.bgColor.uiColor)
            let audioFileURL = await audioFile
            let useCharacterVoice = movieSetting.useCharacterVoice
            Task.detached{
                
                if(useCharacterVoice){
                    await createNewAudioFile(voiceVoxManager:voiceVoxManager,movieSetting:movieSetting, fileURL:fileURL, image: image, duration: Int(movieSetting.totalTime), progressCallback:progressCallback, finishedCallback: finishedCallback, premium: premium)
                }else{
                    await createMovieFromImage(filename:fileURL, image: image, duration: Int(movieSetting.totalTime), movieSetting:movieSetting, progressCallback:progressCallback, audioUrl: audioFileURL,
                                               finishedCallback: finishedCallback, premium:premium
                    )
                }
            }
            
        }
    }
    

    
    var body: some View {
        VStack{
            HStack{
                Image(systemName:"5.circle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Text("Video")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Spacer()
            }.padding()
            VStack {
                if !premium {
                    HStack{
                        Text("CAUTION_MOVIE_LENGTH")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.pink.opacity(1))
                        Spacer()
                        Text("\(MAX_DURATION/60)min")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.pink.opacity(1))

                    }.padding()
                }
                
                if !generating, let player = player {
                    VStack{
                        ZStack{
                            VideoPlayer(player: player)
                                .frame(width: 300, height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .shadow(color:Color(red:43/255, green: 224/255, blue:237/255).opacity(0.8), radius: 10, y:10)
                                .transition(.opacity)
                                .animation(.easeInOut)
                            if !playing {
                                Button(action:{
                                    player.play()
                                    playing = true
                                }){
                                    Image(systemName:"play.circle.fill")
                                        .frame(width:100, height:100)
                                        .font(.system(size: 48, weight: .bold))
                                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                                        .shadow(color:Color(red:43/255, green: 224/255, blue:237/255), radius:5)
                                }
                            }
                        }
                        HStack{
                            ShareLink(item: URL(fileURLWithPath: FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(project.videoFilename).path)) {
                                HStack{
                                    Image(systemName:"link")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("ShareVideoButtonLabel")
                                        .padding()
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                }
                                .frame(width:300)
                                .background(Color(red:27/255, green:170/255, blue:170/255))
                                .cornerRadius(10)

                            }
                        }.padding()
                    }
                } else {
                    VStack{
                        ProgressView(value : progress){
                            Text(progressStatus)
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                        } currentValueLabel: {
                            Text(String(format: "%.0f%% Done", progress*100))
                        }
                        .progressViewStyle(LinearProgressViewStyle(tint: Color(red:43/255, green: 224/255, blue:237/255)))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                        //.frame(width:50, height:50)
                        
                        
                    }
                    .padding()
                    .shadow(color:Color(red:43/255, green: 224/255, blue:237/255).opacity(0.3), radius:3, y:3)
                }
            }
            .onAppear {
                if(startCreateVideo && !generating){
                    generateMovie()
                    startCreateVideo = false
                }
            }
            .onChange(of:startCreateVideo){ newValue in
                if(startCreateVideo && !generating){
                    generateMovie();
                    startCreateVideo = false
                    player = nil
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime), perform: { _ in
                print("Video finished")
                // Your code here
                playing = false
                if let player = player{
                    player.seek(to: CMTime.zero)
                }
            })
         
            
        }.padding(.bottom, 50)
    }
}

class SimpleRecorder: ObservableObject {
    var audioRecorder: AVAudioRecorder!
    var isRecording = false
    
    private var filePath : URL? = nil

    func startRecording(filename:String, extensionStr : String = "wav") {
        let recordingSession = AVAudioSession.sharedInstance()
        do {
            try recordingSession.setCategory(.playAndRecord, mode: .default)
            try recordingSession.setActive(true)
        } catch {
            print("Failed to set up recording session")
        }

        let documentPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioFilename = documentPath.appendingPathComponent(filename + "." + extensionStr)

        let settings = [
            AVFormatIDKey: Int(kAudioFormatLinearPCM),
            AVSampleRateKey: 16000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        do {
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder.record()

            isRecording = true
            self.filePath = audioFilename
        } catch {
            print("Could not start recording")
        }
    }

    func stopRecording() -> URL? {
        audioRecorder.stop()
        isRecording = false
        
        return self.filePath
    }
}

struct MultilineTextField: UIViewRepresentable {
    @Binding var text: String
    var onCommit: (() -> Void)?

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.textColor = .white
        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        uiView.text = text
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UITextViewDelegate {
        var parent: MultilineTextField

        init(_ parent: MultilineTextField) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }

        func textViewDidEndEditing(_ textView: UITextView) {
            parent.onCommit?()
        }
    }
}

struct TranscribeResultView: View
{
    @Binding var movieSetting : MovieSetting
    @Binding var transcribeDatas:[TranscriptionData]
    @State private var opacity = 0.0
    @State private var editedTexts: [String]
    
    @State private var isEditing = -1

    @State private var maxNum = 10
    
    @FocusState private var isFocused: Bool


    init(movieSetting:Binding<MovieSetting>, transcribeDatas: Binding<[TranscriptionData]>) {
        _movieSetting = movieSetting
        _transcribeDatas = transcribeDatas
        _editedTexts = State(initialValue: transcribeDatas.wrappedValue.map { $0.text })
        
        UITextView.appearance().backgroundColor = .clear
    }

    func getColorForVoiceIndex(_ index: Int) -> Color {
            switch index {
            case 0: return .red
            case 1: return .green
            case 2: return .blue
            case 3: return .yellow
            case 4: return .orange
            case 5: return .purple
            case 6: return .brown
            case 7: return .pink
            case 8: return .gray
            case 9: return .black
            default: return .black
            }
        }
    
    var body : some View{
     
        VStack{
            HStack{
                Spacer()
                Text("最大人数 : ")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                
                TextField("",value: $maxNum, formatter: NumberFormatter())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                    .keyboardType(.numberPad)
                /*
                    .toolbar {
                        ToolbarItemGroup(placement: .keyboard) {
                            DissmissKeyboardView()
                        }
                    }
                 */
            }
            .padding(.horizontal)
            ForEach(transcribeDatas.indices, id: \.self) { index in
                let data = transcribeDatas[index]   
                VStack(alignment: .leading) {
                    HStack{
                        Text("\(index).")
                            .padding()
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                        Text("[\(data.startTimeStr)-\(data.endTimeStr)]")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(.white)
                        
                        HStack{
                            Text("Speaker\(data.voiceIndex)")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                            Image(systemName:"arrowtriangle.down.fill")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.vertical, 2)
                        .padding(.horizontal, 7)
                        .background(getColorForVoiceIndex(data.voiceIndex))
                        .cornerRadius(10)
                        .onTapGesture {
                            transcribeDatas[index].voiceIndex = (transcribeDatas[index].voiceIndex+1) % maxNum
                        }

                        Spacer()
                        /*
                        if let similarity = data.similarity {
                            Text("\(similarity)")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.5))
                        }
                         */
                    }
                    if isEditing == index {
                        HStack{
                            TextField("Text",text: $editedTexts[index], onCommit: {
                                transcribeDatas[index].text = editedTexts[index]
                                isEditing = -1
                            })
                            .lineLimit(nil)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                           
                        }
                        .padding(3)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                        .animation(.easeInOut)
                    }else{
                        Text("\(editedTexts[index])")
                            .padding(3)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                            .animation(.easeInOut)
                            .onTapGesture {
                                isEditing = index
                            }
                    }
                    
                }
                .padding()
                Divider()
            }
        }
        .opacity(opacity)
        .transition(.asymmetric(insertion: AnyTransition.opacity.combined(with: .offset(y: -20)), removal: .opacity))
        .animation(.easeInOut)
        .onAppear(){
            if movieSetting.knowSpeakersNum {
                self.maxNum = movieSetting.speakersNum
            }

            withAnimation{
                opacity = 1
            }
        }
        .onDisappear(){
            withAnimation(){
                opacity = 0
            }
        }
    }
    
}

struct CustomTextField: View {
    var placeholder: Text
    @Binding var text: String
    var editingChanged: (Bool)->() = { _ in }
    var commit: ()->() = { }

    var body: some View {
        ZStack(alignment: .leading) {
            if text.isEmpty { placeholder }
            TextField("", text: $text, onEditingChanged: editingChanged, onCommit: commit)
        }
    }
}

struct RecordingView : View{
    @Environment(\.presentationMode) var presentationMode

    @State private var newFileName = ""
    @ObservedObject var recorder = SimpleRecorder()
    @State private var isRecording = false
    
    @Binding var selectedFile : URL?

    var body : some View{
        VStack{
            Text("Recoding Mode")
                .foregroundColor(.white)
            VStack(spacing:0){
                CustomTextField(
                            placeholder: Text("ファイル名").foregroundColor(.gray),
                            text: $newFileName
                        )
                    .padding()
                    .foregroundColor(.white)
                //.background(.gray)
                    .cornerRadius(10)
                Divider()
                    .background(.white)
                    .padding(.horizontal)
            }.frame(minWidth:200)
            Spacer()
                

            Button(action: {
                if(isRecording){
                    self.selectedFile = self.recorder.stopRecording()
                    presentationMode.wrappedValue.dismiss()
                }else{
                    self.recorder.startRecording(filename: newFileName, extensionStr: "wav")
                }
                withAnimation{
                    isRecording.toggle()
                }
            }) {
                    VStack{
                        if(isRecording){
                            Image(systemName:"pause")
                                .font(.system(size: 72, weight: .bold))
                                .frame(width:180, height:180)
                                .foregroundColor(Color(red:170/255, green: 249/255, blue:255/255))
                                .background(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.3))
                                .cornerRadius(180)
                                .shadow(color:Color(red:43/255, green: 224/255, blue:237/255), radius:10)
                                .transition(.opacity)
                        }else{
                            Image(systemName:"mic.fill")
                                .font(.system(size: 72, weight: .bold))
                                .frame(width:180, height:180)
                                .foregroundColor(Color(red:170/255, green: 249/255, blue:255/255))
                                .background(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.3))
                                .cornerRadius(180)
                                .shadow(color:Color(red:43/255, green: 224/255, blue:237/255), radius:10)
                                .transition(.opacity)
                        }
                    }
                }
                .padding()
                .foregroundColor(.white)
                .disabled(newFileName.isEmpty)
            Spacer()
        }
        .padding()
        .background(Color(red:30/255, green:36/255, blue:49/255))
    }
}

class AudioPlayer: NSObject, ObservableObject, AVAudioPlayerDelegate {
    var audioPlayer: AVAudioPlayer?
    @Published var isPlaying = false
    var onFinishedPlaying: (() -> Void)?

    func playAudio(fileURL: URL) {
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: fileURL)
            audioPlayer?.delegate = self
            audioPlayer?.play()
            isPlaying = true
        } catch {
            print("Error: \(error.localizedDescription)")
        }
    }
    
    func stopAudio(){
        audioPlayer?.stop()
        isPlaying = false
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if flag {
            print("Audio finished playing successfully.")
            isPlaying = false
            onFinishedPlaying?()
        } else {
            print("Audio did not finish playing successfully.")
        }
    }
}

struct FileInfo : Hashable{
    let name: String
    let dateCreated: String
    let duration : Int
    let project :Project
}

struct FileUrlInfo : Hashable{
    let url: URL
    let dateCreated: String
    let duration : Int
}

struct Project : Hashable, Codable {
    var projectName : String = ""
    var audioFilename : String = ""
    var videoFilename : String = ""
    var transcriptionFilename : String = ""
    
    var dateCreated : String = ""
}

import Foundation

func getUniqueFilename(path: URL) -> String {
    let fileManager = FileManager.default
    var counter = 1
    var filename = path.lastPathComponent

    let directory = path.deletingLastPathComponent().path()
    var filePath = path.path()

    let filePrefix = (filename as NSString).deletingPathExtension

    while fileManager.fileExists(atPath: filePath) {
        let fileExtension = (filename as NSString).pathExtension
        filename = "\(filePrefix)_\(counter).\(fileExtension)"
        filePath = directory.appending("/\(filename)")
        counter += 1
    }

    return filename
}


struct ProjectDetailView : View{
    
    @Binding var project : Project
    @Binding var movieSetting : MovieSetting
    @ObservedObject var audioPlayer = AudioPlayer()
    
    @State var playing : Bool = false
    
    @State var selectedTab = 0
    @State private var showAlert = false

    @State private var player: AVPlayer?

    //@State private var heartBeatAnimation = false
    //let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    func playAudio(file: String) {
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsURL.appendingPathComponent(file)

        if FileManager.default.fileExists(atPath: fileURL.path) {
            print("file found")
        }else{
            print("not found")
        }

        print("play audio")
        print(file)
        audioPlayer.onFinishedPlaying = { self.playing = false }
        audioPlayer.playAudio(fileURL: fileURL)
    }
    
    func saveVideoToAlbum(_ outputURL: URL) {
        if UIVideoAtPathIsCompatibleWithSavedPhotosAlbum(outputURL.path) {
            UISaveVideoAtPathToSavedPhotosAlbum(outputURL.path, nil, nil, nil)
        }else{
            print("Failed to save video to Album")
        }
    }
    
    func copyToClipboard(_ text: String) {
           let pasteboard = UIPasteboard.general
           pasteboard.string = text
            self.showAlert = true
       }
    
    var body: some View{
        ScrollView{
            VStack{
                
                HStack{
                    Text(project.projectName)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    //.font(.system(size: 24, weight: .bold))
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer()
                    ShareLink(item: URL(fileURLWithPath: FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(project.videoFilename).path)) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 24))
                            .foregroundColor(Color(red: 186/255, green: 250/255, blue:255/255).opacity(1))
                    }
                }.padding(/*.horizontal*/)

                if selectedTab == 0{
                    
                    ZStack{
                        Image(systemName: "music.note")
                            .font(.system(size: 144, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.2))
                            .shadow(color:Color(red:80/255, green: 230/255, blue:255/255).opacity(0.3), radius: 3, y:3)
                        
                        VStack{
                            Spacer()
                            Button(action: {
                                if playing {
                                    audioPlayer.stopAudio()
                                    playing = false
                                } else {
                                    playing = true
                                    
                                    playAudio(file: project.audioFilename)
                                }
                            }) {
                                if playing {
                                    Image(systemName: "pause.circle.fill")
                                        .font(.system(size: 48, weight: .bold))
                                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                                        .shadow(color:Color(red:43/255, green: 224/255, blue:237/255), radius:5)
                                    //.foregroundColor(Color(red:238/255, green: 111/255, blue:180/255).opacity(1))
                                }else{
                                    Image(systemName: "play.circle.fill")
                                        .font(.system(size: 48, weight: .bold))
                                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                                        .shadow(color:Color(red:43/255, green: 224/255, blue:237/255), radius:5)
                                    //.foregroundColor(Color(red:238/255, green: 111/255, blue:180/255).opacity(1))
                                }
                            }
                            Spacer()
                        }
                        
                    }
                    .frame(width:240, height:240)
                    .background(Color(red:30/255, green:36/255, blue:49/255))
                    .cornerRadius(20)
                    .shadow(color:Color(red:80/255, green: 230/255, blue:255/255).opacity(0.2), radius: 3, y:0)
                }else{
                    
                    if let player = self.player{
                        ZStack{
                            VideoPlayer(player: player)
                                .frame(width: 300, height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .shadow(color:Color(red:43/255, green: 224/255, blue:237/255).opacity(0.2), radius: 3, y:0)
                                .transition(.opacity)
                                .animation(.easeInOut)
                            if !playing {
                                Button(action:{
                                    player.play()
                                    playing = true
                                }){
                                    Image(systemName:"play.circle.fill")
                                        .frame(width:100, height:100)
                                        .font(.system(size: 48, weight: .bold))
                                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                                        .shadow(color:Color(red:43/255, green: 224/255, blue:237/255), radius:5)
                                }
                            }
                        }
                        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime), perform: { _ in
                            print("Video finished")
                            // Your code here
                            playing = false
                            player.seek(to: CMTime.zero)
                        })

                    }else{
                        VStack{
                            Spacer()
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                                .shadow(color:Color(red:80/255, green: 230/255, blue:255/255).opacity(0.3), radius: 3, y:3)
                            Spacer()
                        }
                        .frame(width:300, height:300)
                        .background(Color(red:30/255, green:36/255, blue:49/255))
                        .cornerRadius(20)
                        .shadow(color:Color(red:80/255, green: 230/255, blue:255/255).opacity(0.3), radius: 3, y:0)
                        .onAppear(){
                            let fileManager = FileManager.default
                            let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
                            let fileURL = documentsURL.appendingPathComponent(project.videoFilename)

                            if FileManager.default.fileExists(atPath: fileURL.path ) {
                                print("ファイルが存在します")
                                                            
                                self.player = AVPlayer(url: fileURL)
                            } else {
                                print(project.videoFilename)
                                print("ファイルが存在しません")
                            }
                        }
                    }

                    
                }
                
                HStack{
                    Spacer()
                    Button(action:{
                        selectedTab = 0
                    }){
                        HStack{
                            Image(systemName: "music.note")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(selectedTab == 0 ? Color(red:43/255, green: 224/255, blue:237/255) : .white.opacity(0.5))
                                .shadow(color:Color(red:80/255, green: 230/255, blue:255/255).opacity(0.3), radius: 3, y:3)
                            Text("Audio")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(selectedTab == 0 ? Color(red:43/255, green: 224/255, blue:237/255) : .white.opacity(0.5))
                                //.background(Color(red:43/255, green: 224/255, blue:237/255).opacity(selectedTab == 1 ? 0 : 0.3))
                                .cornerRadius(50)

                        }                                .padding(.vertical, 5)

                    }
                    Spacer()

                    Button(action:{
                        selectedTab = 1
                    }){
                        HStack{
                            Image(systemName: "arrowtriangle.right.square.fill")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(selectedTab == 1 ? Color(red:43/255, green: 224/255, blue:237/255) : .white.opacity(0.5))
                                .shadow(color:Color(red:80/255, green: 230/255, blue:255/255).opacity(0.3), radius: 3, y:3)

                            Text("Video")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(selectedTab == 1 ? Color(red:43/255, green: 224/255, blue:237/255) : .white.opacity(0.5))
                            //.background(Color(red:43/255, green: 224/255, blue:237/255).opacity(selectedTab == 0 ? 0 : 0.3))
                                .cornerRadius(50)
                        }  
                        .padding(.vertical, 5)

                    }
                    Spacer()

                }.padding(3)
                
                /*
                HStack{
                    HStack{
                        Spacer()
                        Button(action:{
                            print("test")
                        }){
                            Image(systemName:"slider.horizontal.3")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                            Text("編集開始")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                            
                        }
                        //.frame(width:300)
                        .padding(.horizontal,70)
                        .padding(.vertical,10)
                        Spacer()
                    }
                    .background(Color(red:27/255, green:170/255, blue:170/255))
                    .cornerRadius(5)
                }
                .padding()
                */
                
                                
                VStack{
                    HStack{
                        Text("Transcription")
                            .font(.system(size: 24, weight: .bold))
                        
                        Spacer()
                        Button(action:{
                            
                            var allDataString = ""
                            for transcription in movieSetting.transcriptions {
                                let dataString = transcription.string(speakers:movieSetting.speakers)
                                allDataString += dataString + "\n"
                            }
                            
                            print(allDataString)
                            
                            self.copyToClipboard(allDataString)
                        }){
                            Image(systemName: "clipboard.fill")
                                .font(.system(size: 18))
                                .foregroundColor(Color(red: 186/255, green: 250/255, blue:255/255).opacity(1))
                        } 
                        .alert(isPresented: $showAlert) {
                            Alert(title: Text("Copied!"), message: Text("Transcription has been copied to the clipboard."), dismissButton: .default(Text("OK")))
                        }
                    }
                    VStack{
                        TranscribeResultView(movieSetting:$movieSetting, transcribeDatas: $movieSetting.transcriptions)
                    }.padding()
                }
                .padding()
                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                
                
                
                /*
                 Image(systemName:"play.square.fill")
                 .font(.system(size: 72, weight: .bold))
                 .frame(width:120, height:120)
                 .foregroundColor(.orange)
                 */
                Spacer()
            }
            .padding()
            .background(Color(red:30/255, green:36/255, blue:49/255)).edgesIgnoringSafeArea(.all)
        }
        .background(Color(red:30/255, green:36/255, blue:49/255)).edgesIgnoringSafeArea(.all)

    }
}

struct DeleteProjectButton : View{
    
    @State var file : FileInfo
    
    var callback : () -> Void
    @State private var deleteFile = false
    
    
    var body: some View{
        Button(action:{
            deleteFile = true
        }){
            Image(systemName:"trash.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.red.opacity(0.7))
        }.sheet(isPresented:$deleteFile){
            VStack{
                HStack{
                    Text("Delete Project ")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    Text(file.name)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }
                        //.padding(10)
                HStack{
                    Spacer()
                    Button(action:{
                                                                                    
                        let fileManager = FileManager.default
                        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
                        
                        if !file.project.videoFilename.isEmpty{
                            
                            let videoFileURL = documentsURL.appendingPathComponent(file.project.videoFilename)
                            
                            if FileManager.default.fileExists(atPath: videoFileURL.path){
                                do {
                                    try FileManager.default.removeItem(at: videoFileURL)
                                    print("File removed successfully")
                                } catch {
                                    print("Failed to remove file: \(error)")
                                }
                            }
                        }

                        if !file.project.projectName.isEmpty {
                            let projFileURL = documentsURL.appendingPathComponent(file.project.projectName + ".proj")
                            if FileManager.default.fileExists(atPath: projFileURL.path){
                                do {
                                    try FileManager.default.removeItem(at: projFileURL)
                                    print("File removed successfully")
                                } catch {
                                    print("Failed to remove file: \(error)")
                                }
                            }

                            let editFileURL = documentsURL.appendingPathComponent(file.project.projectName + "_editor.json")
                            if FileManager.default.fileExists(atPath: editFileURL.path){
                                do {
                                    try FileManager.default.removeItem(at: editFileURL)
                                    print("File removed successfully")
                                } catch {
                                    print("Failed to remove file: \(error)")
                                }
                            }
                        }

                        deleteFile = false
                        callback()
                    }){
                        Text("Delete")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .padding()
                    .foregroundColor(.white)
                    .background(.red)
                    .cornerRadius(10)
                    Button(action:{
                        deleteFile = false
                    }){
                        Text("Cancel")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .padding()
                    .foregroundColor(.white)
                }
                .padding()
                Spacer()
            }
            .padding(30)
            .presentationDetents([/*.medium*/ .fraction(0.3) ])
            .ignoresSafeArea()
            .background(Color(red:40/255, green:46/255, blue:69/255)).edgesIgnoringSafeArea(.all)

        }
    }
}

struct FileViewerView: View {
    @State private var isImporting = false
    @State private var startRecording = false
    @State private var playingTrack = -1
    @ObservedObject var audioPlayer = AudioPlayer()
    @State private var showVideoDetail = false

    @State private var files: [FileInfo] = []

    @State private var selectedFile = URL(string:"")

    @State private var project =  Project()
    
    @State private var movieSettingToShow = MovieSetting()
    
    @State private var showPremium = false
    @AppStorage("premium") var premium = false

    func getAudioFiles() -> Void {
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        var gotFiles: [FileInfo] = []

        do {
            let fileURLs = try fileManager.contentsOfDirectory(at: documentsURL, includingPropertiesForKeys: nil)
            for url in fileURLs {
                let pathExtension = url.pathExtension
                
                if pathExtension == "proj" {
                    let attributes = try fileManager.attributesOfItem(atPath: url.path)
                    let creationDate = attributes[FileAttributeKey.creationDate] as? Date
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "yyyy/MM/dd"
                    let dateCreated = dateFormatter.string(from: creationDate ?? Date())
                    
                    let durationInSeconds = 30
                    
                    var projectPath = url
                    var projectNamePath = projectPath.deletingPathExtension().lastPathComponent
                    var project = loadProjectSetting(projectName: projectNamePath)
                    
                    print(project)
                    
                    if let project = project{
                        gotFiles.append(FileInfo(name: projectNamePath, dateCreated: dateCreated, duration:Int(durationInSeconds), project: project))
                    }
                }
            }
        } catch {
            print("Error while enumerating files \(documentsURL.path): \(error.localizedDescription)")
        }

        if premium {
            files = gotFiles
        }else{
            files = Array(gotFiles.prefix(5))
        }
    }
    

    
    func playAudio(file: String) {
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsURL.appendingPathComponent(file)
        
        audioPlayer.onFinishedPlaying = { self.playingTrack = -1 }
        audioPlayer.playAudio(fileURL: fileURL)
    }
    
    var body: some View {
        ScrollView{
            VStack{
                HStack{
                    Image(systemName:"folder.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                        .shadow(color:Color(red:43/255, green: 224/255, blue:237/255).opacity(0.5), radius: 3, y:3)
                    Text("Projects")
                        .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    .shadow(color:Color(red:43/255, green: 224/255, blue:237/255).opacity(0.5), radius: 3, y:3)

                    Spacer()
                    
                    Button(action: {
                        if !premium {
                            showPremium = true
                        }
                    }) {
                        HStack{
                            if premium {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                                Text("Premium")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                                    .frame(width:100)
                            }else{
                                Image(systemName: "star.circle.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                                Text("GetPremium")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                                    .frame(width:110)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 6)
                        //.background(Color(red:249/255, green: 49/255, blue:119/255))
                        .background(premium ? LinearGradient(gradient: Gradient(colors: [.green, .green]), startPoint: .leading, endPoint: .trailing) : LinearGradient(gradient: Gradient(colors: [Color(red:249/255, green: 49/255, blue:119/255), .pink]), startPoint: .leading, endPoint: .trailing))

                        .cornerRadius(10)
                    }.sheet(isPresented: $showPremium){
                        PremiumMemberInAppPurchaseView()
                    }
                    
                    /*
                    Button(action: {
                        isImporting = true
                    }) {
                        Image(systemName: "waveform.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    }
                    .fileImporter(
                        isPresented: $isImporting,
                        allowedContentTypes: [.audio],
                        allowsMultipleSelection: false
                    ) { result in
                        switch result {
                        case .success(let urls):
                            guard let url = urls.first else { return }
                            audioPlayer.playAudio(fileURL: url)
                        case .failure(let error):
                            print("File Import Failed: \(error)")
                        }
                    }
                    Button(action: {
                        startRecording = true
                    }) {
                        Image(systemName: "mic.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    }.sheet(isPresented: $startRecording){
                        RecordingView(selectedFile: $selectedFile)
                    }
                     */
                }
                VStack{
                    if files.count == 0 {
                        HStack{
                            Text("No Projects...")
                                .padding()
                                .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                        }.padding()
                    }
                    ForEach(Array(files.enumerated()), id: \.element) { index, file in
                        HStack{
                            VStack{
                                HStack{
                                    Button(action: {
                                        if !file.project.audioFilename.isEmpty {
                                            if playingTrack == index {
                                                audioPlayer.stopAudio()
                                                playingTrack = -1
                                            } else {
                                                playAudio(file: file.project.audioFilename)
                                                playingTrack = index
                                            }
                                        }
                                    }) {
                                        if playingTrack == index {
                                            Image(systemName: "pause.circle.fill")
                                                .font(.system(size: 24))
                                                .foregroundColor(Color(red: 186/255, green: 250/255, blue:255/255).opacity(1))
                                                //.foregroundColor(Color(red:238/255, green: 111/255, blue:180/255).opacity(1))
                                        }else{
                                            Image(systemName: "play.circle.fill")
                                                .font(.system(size: 24))
                                                .foregroundColor(file.project.audioFilename.isEmpty || !isFileExistsInDocument(filename:file.project.audioFilename) ? Color.gray : Color(red: 186/255, green: 250/255, blue:255/255).opacity(1))
                                                //.foregroundColor(Color(red:238/255, green: 111/255, blue:180/255).opacity(1))
                                        }
                                    }
                                    Image(systemName:"play.square.fill")
                                        .font(.system(size: 24, weight: .bold))
                                        //.frame(width:40, height:40)
                                        //.foregroundColor(.white)
                                        .foregroundColor(file.project.videoFilename.isEmpty || !isFileExistsInDocument(filename: file.project.videoFilename) ? Color.gray : Color(red: 186/255, green: 250/255, blue:255/255).opacity(1))
                                        //.foregroundColor(Color(red:238/255, green: 111/255, blue:180/255).opacity(1))

                                    VStack{
                                        HStack{
                                            Text(file.name)
                                                .font(.system(size: 24, weight: .bold))
                                                .foregroundColor(.white)
                                            //.foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                .frame(maxWidth: .infinity, alignment: .center) // This will stretch the text to the full width and center it
                                            DeleteProjectButton(file:file, callback:getAudioFiles)
                                        }
                                        HStack{
                                            Text(file.dateCreated)
                                                .font(.system(size: 8, weight: .bold))
                                                .foregroundColor(.white.opacity(0.7))
                                            Spacer()
                                            Image(systemName:"clock")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(.white.opacity(0.7))
                                            Text(timeString(duration: file.duration))
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(.white)
                                            Image(systemName:"text.bubble")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(.white.opacity(0.7))
                                            if let movieSetting =  loadEditSetting(projectName: file.project.projectName){
                                                Text("\(movieSetting.transcriptions.count)")
                                                    .font(.system(size: 12, weight: .bold))
                                                    .foregroundColor(.white)
                                            }else{
                                                Text("0")
                                                    .font(.system(size: 12, weight: .bold))
                                                    .foregroundColor(.white)
                                            }

                                        }
                                    }
                                    Spacer()
                                }
                                .onTapGesture {
                                    self.project = file.project
                                    self.project.dateCreated = timeString(duration: file.duration)

                                    if let movieSetting =  loadEditSetting(projectName: self.project.projectName){
                                        self.movieSettingToShow = movieSetting
                                    }else{
                                        self.movieSettingToShow = MovieSetting()
                                    }
                                    
                                    showVideoDetail.toggle()
                                }.sheet(isPresented: $showVideoDetail){
                                    ProjectDetailView(project:$project, movieSetting:$movieSettingToShow)
                                }
                            }
                            Divider()
                                .tint(.white)
                                .foregroundColor(.white)
                        }.padding(.vertical)
                    }
                    
                }
                Spacer()
            }
            .padding()
            .background(Color(red:30/255, green:36/255, blue:49/255))
            .onAppear(perform: getAudioFiles)

        }
    }
}



struct CircleProgressView: View {
    @Binding var progress: Int
    @Binding var remainTime : Float
    @Binding var mode : ModelStatus
    @State private var opacity = 0.0

    var body: some View {
        ZStack {
            Circle()
                .stroke(lineWidth: 20.0)
                .opacity(0.3)
                .foregroundColor(Color(red:105/255, green: 214/255, blue:223/255))
                .background(progress == 100 ?
                            Color(red:38/255, green:172/255, blue:182/255).opacity(0.3):
                                Color.white.opacity(0)
                )
                .cornerRadius(100)
                .animation(.default)

            Circle()
                .trim(from: 0.0, to: CGFloat(progress)/100.0)
                .stroke(style: StrokeStyle(lineWidth: 20.0, lineCap: .round, lineJoin: .round))
                .foregroundColor(Color(red:170/255, green: 249/255, blue:255/255))
                .rotationEffect(Angle(degrees: 270.0))
                .animation(.linear)
                .overlay(
                    Circle()
                        .trim(from: -0.01, to: CGFloat(progress)/100.0 + (progress != 0 ?  0.03: 0.0))
                        .stroke(Color(red:43/255, green: 224/255, blue:237/255), lineWidth: 30)
                        .rotationEffect(Angle(degrees: 265.0))
                        .blur(radius: 7)
                        .animation(.linear)
                        //.opacity(0.8)
                )
            
            VStack{
                Text(String(format: "%d %%", progress))
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                
                if(progress == 0){
                    Text("Analyzing")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                }else{
                    if (mode == ModelStatus.DIALIZATION){
                        Text("Recognizing")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    }else if(mode == ModelStatus.INFERRING){
                        let hour = Int(remainTime/3600.0)
                        let min = Int((Int(remainTime) % 3600)/60)
                        let second = ((Int(remainTime) % 3600)%60)
                        
                        Text(String(localized:"RemainTime")+String(format:"%02d:%02d:%02d", hour, min, second))
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    }
                }
            }
        }
        .opacity(opacity)
        .transition(.asymmetric(insertion: AnyTransition.opacity.combined(with: .offset(y: -20)), removal: .opacity))
        .animation(.easeInOut(duration: 3))
        .onAppear(){
            withAnimation{
                opacity = 1
            }
        }
        .onDisappear(){
            withAnimation(){
                opacity = 0
            }
        }
    }
}

struct SelectingFileView : View{
    @Environment(\.presentationMode) var presentationMode

    @State private var isImporting = false
    @Binding var selectedFile : URL?
    
    @State private var files:[FileUrlInfo] = []
    
    func getAudioFiles () -> Void{
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        var gotFiles: [FileUrlInfo] = []

        do {
            let fileURLs = try fileManager.contentsOfDirectory(at: documentsURL, includingPropertiesForKeys: nil)
            for url in fileURLs {
                let pathExtension = url.pathExtension
                if pathExtension == "mp3" || pathExtension == "wav" || pathExtension == "m4a" {
                    let attributes = try fileManager.attributesOfItem(atPath: url.path)
                    let creationDate = attributes[FileAttributeKey.creationDate] as? Date
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "yyyy/MM/dd"
                    let dateCreated = dateFormatter.string(from: creationDate ?? Date())
                    
                    let asset = AVURLAsset(url: url, options: nil)
                    let duration = asset.duration
                    let durationInSeconds = CMTimeGetSeconds(duration)
                    
                    gotFiles.append(FileUrlInfo(url: url, dateCreated: dateCreated, duration:Int(durationInSeconds)))
                }
            }
        } catch {
            print("Error while enumerating files \(documentsURL.path): \(error.localizedDescription)")
        }

        files = gotFiles
    }
    
    var body : some View{
        ScrollView{
            VStack{
                Button(action:{
                    isImporting = true
                }){
                    HStack{
                        Image(systemName: "folder.fill")
                        Text("FindFromFolder")
                    }
                    .frame(width:300)
                    .padding(.vertical, 10)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .background(Color(red:27/255, green:170/255, blue:170/255))
                    .cornerRadius(10)
                    .shadow(radius:3, y:3)
                }.fileImporter(
                    isPresented: $isImporting,
                    allowedContentTypes: [.audio],
                    allowsMultipleSelection: false
                ) { result in
                    switch result {
                    case .success(let urls):
                        guard let url = urls.first else { return }
                        do {
                            var audioFile : AVAudioFile?  = nil
                            
                            let gotAccess = url.startAccessingSecurityScopedResource()
                            
                            if !gotAccess { return }
                            
                            
                            let fileManager = FileManager.default
                            let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]

                            let copiedFilename = getUniqueFilename(path: documentsURL.appending(component: url.lastPathComponent))
                            var copiedURL = documentsURL.appending(component: copiedFilename)

                            if !FileManager.default.fileExists(atPath: copiedURL.path){
                                print("Same file is here")
                                //try FileManager.default.removeItem(at: copiedURL)
                                //try FileManager.default.removeItem(at: copiedURL.deletingPathExtension())
                                print("Try to delete it")
                            }
                            
                            do {
                                try FileManager.default.copyItem(atPath: url.path, toPath: copiedURL.path)
                                print("File copied successfully to \(copiedURL)")
                            } catch {
                                print("Error copying file: \(error.localizedDescription)")
                            }

                            url.stopAccessingSecurityScopedResource()

                            
                            audioFile = try AVAudioFile(forReading: copiedURL)
                            
                            // Check if the file is a 16kHz WAV file
                            if audioFile!.fileFormat.sampleRate == 16000 && audioFile!.fileFormat.settings[AVFormatIDKey] as! AudioFormatID == kAudioFormatLinearPCM {
                                print("The file is already a 16kHz WAV file.")
                                selectedFile = copiedURL
                            }else{
                                print("The file is not a 16kHz WAV file.")
                                let fileManager = FileManager.default
                                let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
                                
                                let filename = copiedURL.deletingPathExtension().lastPathComponent + "_16khz.wav"
                                let outputFilename = getUniqueFilename(path: url.deletingLastPathComponent().appending(component: filename))
                                let outputUrl = documentsURL.appending(component: outputFilename)
                                
                                convertTo16kHzWav(inputURL: copiedURL, outputURL: outputUrl)
                                selectedFile = outputUrl
                            }
                            

                            presentationMode.wrappedValue.dismiss()
                            
                        } catch {
                            print("File Import Failed \(error)")
                        }
                    case .failure(let error):
                        print("File Import Failed: \(error)")
                    }
                }
                
                HStack{
                    Text("CreatedFile")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    Spacer()
                }
                .padding()
                if files.count == 0{
                    Text("NoAudioFileFound")
                        .padding()
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                }else{
                    ForEach(Array(files.enumerated()), id: \.element) { index, file in
                        HStack{
                            VStack{
                                Text(file.dateCreated)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.gray)
                                HStack{
                                    
                                    VStack{
                                        Button(action: {
                                            let audioFile = try! AVAudioFile(forReading: file.url)
                                            
                                            // Check if the file is a 16kHz WAV file
                                            if audioFile.fileFormat.sampleRate == 16000 && audioFile.fileFormat.settings[AVFormatIDKey] as! AudioFormatID == kAudioFormatLinearPCM {
                                                print("The file is already a 16kHz WAV file.")
                                                selectedFile = file.url
                                            }else{
                                                print("The file is not a 16kHz WAV file.")
                                                
                                                
                                                let fileManager = FileManager.default
                                                let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]

                                                let filename = file.url.deletingPathExtension().lastPathComponent + "_16khz.wav"
                                                let outputFilename = getUniqueFilename(path: file.url.deletingLastPathComponent().appending(component: filename))
                                                let outputUrl = documentsURL.appending(component: outputFilename)

                                                                                            
                                                convertTo16kHzWav(inputURL: file.url, outputURL: outputUrl)
                                                selectedFile = outputUrl
                                                
                                            }
                                            presentationMode.wrappedValue.dismiss()
                                        }) {
                                            Text(file.url.lastPathComponent)
                                                .font(.system(size: 24, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                        HStack{
                                            Spacer()
                                            Image(systemName:"clock")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(.white)
                                            Text(timeString(duration: file.duration))
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                    }
                                    Spacer()
                                }
                            }
                        }
                    }
                }
                Spacer()
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(red:30/255, green:36/255, blue:49/255))
            .edgesIgnoringSafeArea(.all)
            .onAppear(perform: getAudioFiles)
        }
        .background(Color(red:30/255, green:36/255, blue:49/255))
        .edgesIgnoringSafeArea(.all)
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) private var presentationMode

    func makeUIViewController(context: UIViewControllerRepresentableContext<ImagePicker>) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: UIViewControllerRepresentableContext<ImagePicker>) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        var parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }

            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}


struct ImagePickerSimpleContentView: View {
    @State private var showingImagePicker = false
    @State private var image: Image? = nil
    @State private var uiImage: UIImage? = nil
    @State var filename = "savedImage.png"
    
    let callback : (URL)->Void

    let backgroundColor : UIColor
    let overwriteImage : Bool
    

    var body: some View {
        VStack {

            Button(action: {
                self.showingImagePicker = true
            }) {
                if (image != nil){
                    image?.resizable()
                            .frame(width: 50, height: 50)
                            .clipShape(RoundedRectangle(cornerRadius: 25))
                }else{
                    HStack{
                        Image(systemName: "photo.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(width: 50, height: 50)
                    //.foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    //.background(Color(red:43/255, green: 224/255, blue:237/255))
                    .foregroundColor(Color(uiColor: backgroundColor))
                    .background(Color(uiColor: backgroundColor))
                    .cornerRadius(50)
                    .shadow(color:.white.opacity(0.2), radius: 3, x:0,y:3)
                }

            }
        }
        .sheet(isPresented: $showingImagePicker, onDismiss: loadImage) {
            ImagePicker(selectedImage: self.$uiImage)
        }
    }

    func loadImage() {
        guard let selectedImage = uiImage else { return }
        image = Image(uiImage: selectedImage)
        saveImage(image: selectedImage)
    }

    func saveImage(image: UIImage) {
        if let data = image.pngData() {
            var filenameInDocument = getDocumentsDirectory().appendingPathComponent(filename)
            if overwriteImage {
                try? data.write(to: filenameInDocument)
                callback(filenameInDocument)
            }else{
                let url = filenameInDocument.deletingLastPathComponent().appending(component: getUniqueFilename(path: filenameInDocument))
                try? data.write(to: url)
                callback(url)
                
            }
        }
    }

    func getDocumentsDirectory() -> URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0]
    }
}

struct ColorPicker: UIViewControllerRepresentable {
    @Binding var color: UIColor

    func makeUIViewController(context: Context) -> some UIViewController {
        let picker = UIColorPickerViewController()
        picker.delegate = context.coordinator
        picker.selectedColor = color
        return picker
    }

    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
        // No-op
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIColorPickerViewControllerDelegate {
        var parent: ColorPicker

        init(_ parent: ColorPicker) {
            self.parent = parent
        }

        func colorPickerViewControllerDidSelectColor(_ viewController: UIColorPickerViewController) {
            parent.color = viewController.selectedColor
            //viewController.dismiss(animated: true, completion: nil)
        }
        
        func colorPickerViewControllerDidFinish(_ viewController: UIColorPickerViewController) {
            parent.color = viewController.selectedColor
            viewController.dismiss(animated: true, completion: nil)
        }
    }
}

struct ColorPickerRectangle : View{
    @State private var showingColorPicker = false

    @Binding var color:CodableColor
    
    @State private var selectedColor :UIColor = UIColor.white
    
    var body: some View{
        Rectangle()
            .fill(Color(uiColor:color.uiColor ))
            .background(Color(uiColor: color.uiColor))
            .foregroundColor(Color(uiColor: color.uiColor))
            .frame(width:60, height:20)
            .cornerRadius(10)
            .padding(5)
            .onTapGesture {
                showingColorPicker = true
            }
            .sheet(isPresented: $showingColorPicker) {
                ColorPicker(color: $selectedColor)
            }
            .onChange(of: selectedColor) { newValue in
                color.setColor(auiColor: newValue)
            }.onAppear(){
                selectedColor = color.uiColor
            }
    }
}


struct ColorPickerCircle : View{
    @State private var showingColorPicker = false

    @Binding var color:CodableColor
    
    @State private var selectedColor :UIColor = UIColor.white

    var body: some View{
        Circle()
            .fill(Color(uiColor:color.uiColor ))
            .background(Color(uiColor: color.uiColor))
            .foregroundColor(Color(uiColor: color.uiColor))
            .frame(width:30, height:30)
            .cornerRadius(15)
            .shadow(color:Color(red:43/255, green: 224/255, blue:237/255).opacity(0.3), radius:3)
            .padding()
            .onTapGesture {
                showingColorPicker = true
            }
            .sheet(isPresented: $showingColorPicker) {
                ColorPicker(color: $selectedColor)
            }
            .onChange(of: selectedColor) { newValue in
                color.setColor(auiColor: newValue)
            }.onAppear(){
                selectedColor = color.uiColor
            }
    }
}

class DecorateLabel: UILabel {
    var strokeColor:UIColor = UIColor.white
    var strokeSize:CGFloat = 2.0
    var fontSize:CGFloat = 12.0 {
        didSet {
            self.setNeedsDisplay() // Redraw the label
        }
    }


    override func drawText(in rect: CGRect) {
        if let context = UIGraphicsGetCurrentContext() {
            let textColor = self.textColor

            context.setLineWidth(self.strokeSize)
            context.setLineJoin(CGLineJoin.round)
            context.setTextDrawingMode(.stroke)
            self.textColor = self.strokeColor
            super.drawText(in: rect)

            context.setTextDrawingMode(.fill)
            self.textColor = textColor
            self.font = UIFont.boldSystemFont(ofSize: fontSize)
            self.textAlignment = .center

        }
        super.drawText(in: rect)
    }
}


struct DecorateLabelRepresentable: UIViewRepresentable {
    var text: String
    @Binding var movieSetting:MovieSetting
    @Binding var width:Double

    func makeUIView(context: Context) -> DecorateLabel {
        let label = DecorateLabel()
        
        label.strokeColor = movieSetting.fontStrokeColor.uiColor
        label.textColor = .white
        label.strokeSize = movieSetting.fontStrokeWidth
        label.fontSize = CGFloat(movieSetting.fontSize) / CGFloat(movieSetting.width) * CGFloat(width)
        label.text = text
        return label
    }

    func updateUIView(_ uiView: DecorateLabel, context: Context) {
        uiView.strokeColor = movieSetting.fontStrokeColor.uiColor
        uiView.textColor = .white
        uiView.strokeSize = movieSetting.fontStrokeWidth / CGFloat(movieSetting.width) * CGFloat(width)
        uiView.fontSize = CGFloat(movieSetting.fontSize) / CGFloat(movieSetting.width) * CGFloat(width)
        uiView.text = text
    }
}


struct DraggableImageView: View {
    @EnvironmentObject var voiceVoxManager : VoiceVoxManager

    @State private var pos = CGPoint(x: 100, y: 100)
    @State private var position = CGSize(width: -18,  height: 54.0)
    
    @State private var positionText = CGPoint(x: 150, y: 150)
    @State private var lastPositionText = CGSize(width: -17, height: 54.0)
    
    @State private var width = 300.0
    
    @State private var defaultImageSize = 100.0
    
    @Binding var movieSetting: MovieSetting
    @State private var isOn = false
    
    @State private var textWScale = 1.0
    @State private var textHScale = 1.0

    private let defaultW = 150.0
    @State private var textW = 150.0
    private let defaultH = 50.0
    @State private var textH = 50.0
    
    @State private var isSpeakerDetailExpanded = false
    @State private var isSizeAdjustExpanded = false
    
    @State private var editTextIndex = -1

    func setSpeakerImage(for index: Int) -> (URL) -> Void {
        return { url in
            if(self.movieSetting.speakers.count > index){
                self.movieSetting.speakers[index].image = url
                print(url)
            } else {
                print("Not Enough Speaker : \(index)")
            }
        }
    }
    
    
    var body: some View {
        VStack{
            HStack{
                Image(systemName: "speaker.wave.2.bubble.left.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                Text("SpeackerSetting")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                Spacer()
            }
            
            VStack{
                HStack{
                    Toggle(isOn: $movieSetting.useCharacterVoice) {
                        Text("UseCharacterVoice")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    }
                    .tint(Color(red:43/255, green: 224/255, blue:237/255))
                }

                if movieSetting.useCharacterVoice{
                    Text("PleaseDownlaodVoices")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                }

            }.padding()
            
            
            ScrollView(.horizontal) {
                HStack{
                    ForEach(movieSetting.speakers.indices, id: \.self) { index in
                        VStack{
                            VStack{
                                Spacer()
                                if editTextIndex != index {
                                    Text("\(index):"+movieSetting.speakers[index].name)
                                        .multilineTextAlignment(.center)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                                        .onTapGesture {
                                            editTextIndex = index
                                        }
                                }else{
                                    TextField("Name:", text:$movieSetting.speakers[index].name, onCommit:{
                                        editTextIndex = -1
                                    })
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                                }
                                Spacer()
                            }

                            ZStack{
                                ImagePickerSimpleContentView(filename:movieSetting.speakers[index].name + ".png", callback:setSpeakerImage(for: index),
                                                             backgroundColor:movieSetting.colors[index % movieSetting.colors.count].uiColor,
                                                             overwriteImage:true
                                )
                                VStack{
                                    Spacer()
                                    HStack{
                                        Spacer()
                                        Image(systemName:"trash.fill")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.red)
                                            .onTapGesture {
                                                movieSetting.speakers.remove(at: index)
                                            }
                                    }
                                }

                            }
                            
                            ColorPickerRectangle(color: $movieSetting.colors[index % $movieSetting.colors.count])
                            
                            if movieSetting.useCharacterVoice {
                                SpeakerSelector(selectedStyleID: $movieSetting.speakers[index].styleId).environmentObject(voiceVoxManager)
                            }
                        }.padding(3)
                    }
                    
                    if movieSetting.speakers.count < 10 {
                        VStack{
                            Spacer()
                            /*
                            Text("addSpeakerMore")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                             */
                            HStack{
                                Image(systemName:"plus")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 40, height:40)
                            }
                            .frame(width: 50, height:50)
                            .background(Color(red:43/255, green: 224/255, blue:237/255))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                            .cornerRadius(50)
                            .shadow(radius: 3, y:3)
                            .onTapGesture {
                                let num = movieSetting.speakers.count + 1
                                var x : CGFloat = CGFloat(movieSetting.width)/2
                                var y : CGFloat = CGFloat(movieSetting.height)/2
                                if movieSetting.speakers.count > 0 {
                                    let speakerA = movieSetting.speakers[movieSetting.speakers.count-1]
                                    x = speakerA.x + 10
                                    y = speakerA.y + 10
                                }
                                let speakerX = Speaker(image: nil, x: x, y:y, name:"Speaker\(num)")
                                movieSetting.speakers.append(speakerX)
                            }
                            Spacer()

                            /*
                            
                            Rectangle()
                                .fill(Color.white.opacity(0))
                                .frame(width:50, height:0)
                                .padding()
                             */
                        }
                    }
                    Spacer()
                    
                }.padding()
            }
            
            
            HStack{
                Text("詳細")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                Spacer()
                if isSpeakerDetailExpanded {
                    Image(systemName:"chevron.up")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                }else{
                    Image(systemName:"chevron.down")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                }
            }
            .padding(.horizontal)
            .onTapGesture(){
                withAnimation(.easeInOut(duration: 0.3)){
                    isSpeakerDetailExpanded.toggle()
                }
            }
            
            if isSpeakerDetailExpanded{
                VStack{
                    Toggle(isOn: $movieSetting.toggleAlphe) {
                        Text("NotSpeakerTransparent")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    }
                    .tint(Color(red:43/255, green: 224/255, blue:237/255))
                    Toggle(isOn: $movieSetting.showSpeakerName) {
                        Text("ShowSpeakerName")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    }
                    .tint(Color(red:43/255, green: 224/255, blue:237/255))
                }.padding()
            }
            
            
            HStack{
                Image(systemName: "rectangle.and.arrow.up.right.and.arrow.down.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                Text("SizeSetting")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                Spacer()
                if isSizeAdjustExpanded {
                    Image(systemName:"chevron.up")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                }else{
                    Image(systemName:"chevron.down")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                }
            }
            .padding(.vertical)
            .onTapGesture(){
                withAnimation(.easeInOut(duration: 0.3)){
                    isSizeAdjustExpanded.toggle()
                }
            }
            
            if isSizeAdjustExpanded {
                VStack{
                    VStack{
                        HStack{
                            Image(systemName: "photo.circle.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                            Text("ImageSize")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                            Spacer()
                        }
                        Slider(value: $movieSetting.speakerImageScale, in: 0.1...2.0)
                            .tint(Color(red:43/255, green: 224/255, blue:237/255))
                            .onChange(of: movieSetting.speakerImageScale) { newValue in
                                //print("Slider value changed to: \(newValue)")
                                let ratio = Double(movieSetting.width) / Double(width)
                                movieSetting.speakerImageSize = 100.0 * Double(movieSetting.speakerImageScale) * ratio
                            }
                        
                        HStack{
                            Image(systemName: "rectangle.portrait.arrowtriangle.2.outward")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                            Text("TextW")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                            Spacer()
                        }
                        
                        Slider(value: $textWScale, in: 0.1...5.0)
                            .tint(Color(red:43/255, green: 224/255, blue:237/255))
                            .onChange(of: textWScale) { newValue in
                                //print("Slider value changed to: \(newValue)")
                                self.textW = defaultW * textWScale
                                
                                let ratio = Double(movieSetting.width) / Double(width)
                                movieSetting.textW = textW * ratio
                            }
                        
                        HStack{
                            Image(systemName: "rectangle.arrowtriangle.2.outward")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                            Text("TextH")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                            Spacer()
                        }
                        Slider(value: $textHScale, in: 0.1...5.0)
                            .tint(Color(red:43/255, green: 224/255, blue:237/255))
                            .onChange(of: textHScale) { newValue in
                                //print("Slider value changed to: \(newValue)")
                                textH = defaultH * textHScale
                                
                                let height = (Double(width) * Double(movieSetting.height) / Double(movieSetting.width))
                                let ratio = Double(movieSetting.height) / Double(height)
                                movieSetting.textH = textH * ratio
                            }
                        
                    }.padding()
                }
            }
            
            HStack{
                Image(systemName: "arrow.up.and.down.and.arrow.left.and.right")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                Text("PositionAlignment")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                Spacer()
            }
            ZStack{
                if movieSetting.bgImage != nil{
                    AsyncImage(url: movieSetting.bgImage)
                    { phase in
                        switch phase {
                        case .success(let image):
                            // 画像の読み込みに成功した場合
                            image.resizable()
                                .aspectRatio(contentMode: .fill)
                        case .failure:
                            // 画像の読み込みに失敗した場合
                            EmptyView()
                        case .empty:
                            // 画像の読み込みに失敗した場合
                            EmptyView()

                        @unknown default:
                            EmptyView()
                        }
                    }
                }
                ForEach(movieSetting.speakers.indices, id: \.self) { index in
                    HStack{
                        if self.movieSetting.speakers.count > index, let imageUrl = self.movieSetting.speakers[index].image {
                            AsyncImage(url: imageUrl)
                            { phase in
                                switch phase {
                                case .success(let image):
                                    // 画像の読み込みに成功した場合
                                    image.resizable()
                                        .aspectRatio(contentMode: .fill)
                                case .failure:
                                    // 画像の読み込みに失敗した場合
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 64 * self.movieSetting.speakerImageScale, weight: .bold))
                                        .foregroundColor(.white)
                                case .empty:
                                    // 画像の読み込みに失敗した場合
                                    //Image(systemName: "person.crop.circle")
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 64 * self.movieSetting.speakerImageScale, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                @unknown default:
                                    EmptyView()
                                }
                            }
                        }else{
                            Image(systemName: "person.fill")
                                .font(.system(size: 64 * self.movieSetting.speakerImageScale, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .frame(width: defaultImageSize * self.movieSetting.speakerImageScale, height: defaultImageSize * self.movieSetting.speakerImageScale)
                    .foregroundColor(Color(uiColor:self.movieSetting.colors[index % self.movieSetting.colors.count].uiColor))
                    .background(Color(uiColor:self.movieSetting.colors[index % self.movieSetting.colors.count].uiColor))
                    .cornerRadius(defaultImageSize * self.movieSetting.speakerImageScale)
                    .shadow(color:.white.opacity(0.2), radius: 3, x:0,y:3)
                    .position(CGPoint(x:self.movieSetting.speakers[index].x, y:self.movieSetting.speakers[index].y))
                    .gesture(
                        DragGesture()
                            .onChanged { gesture in
                                self.movieSetting.speakers[index].x = gesture.location.x
                                self.movieSetting.speakers[index].y = gesture.location.y
                                
                                let height = (Double(width) * Double(movieSetting.height) / Double(movieSetting.width))
                                self.movieSetting.speakers[index].movieX =  Double(movieSetting.width) *  gesture.location.x / width
                                self.movieSetting.speakers[index].movieY =  Double(movieSetting.height) * gesture.location.y / height

                            }
                            .onEnded { gesture in
                                self.movieSetting.speakers[index].x = gesture.location.x
                                self.movieSetting.speakers[index].y = gesture.location.y
                                
                                let height = (Double(width) * Double(movieSetting.height) / Double(movieSetting.width))
                                self.movieSetting.speakers[index].movieX =  Double(movieSetting.width) *  gesture.location.x / width
                                self.movieSetting.speakers[index].movieY =  Double(movieSetting.height) * gesture.location.y / height
                            
                                print("movieX \(index) : \(self.movieSetting.speakers[index].movieX)")
                                print("movieY \(index) : \(self.movieSetting.speakers[index].movieY)")
                            }
                    )
                }

                DecorateLabelRepresentable(text: String(localized: "TextWillShowHere"), movieSetting:$movieSetting, width:$width)
                    .frame(width: textW, height: textH)
                    .background(Color(red:30/255, green:36/255, blue:49/255).opacity(0.2))
                    .cornerRadius(5)
                    .shadow(color:.white.opacity(0.2), radius: 3, x:0,y:3)

                    .position(CGPoint(x:positionText.x, y:positionText.y))
                    .gesture(
                        DragGesture()
                            .onChanged { gesture in
                                positionText.x = gesture.location.x
                                positionText.y = gesture.location.y
                            }
                            .onEnded { gesture in
                                positionText.x = gesture.location.x
                                positionText.y = gesture.location.y

                                let height = (Double(width) * Double(movieSetting.height) / Double(movieSetting.width))
                                self.movieSetting.textX = Double(movieSetting.width) *  gesture.location.x / width
                                self.movieSetting.textY = Double(movieSetting.height) * gesture.location.y / height
                            }
                    )
            }
            .frame(width: width, height: width * Double(movieSetting.height) / Double(movieSetting.width))
            .foregroundColor(Color(uiColor:movieSetting.bgColor.uiColor))
            .background(Color(uiColor:movieSetting.bgColor.uiColor))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .shadow(color:Color(red:43/255, green: 224/255, blue:237/255).opacity(0.3), radius: 3, y:3)
        }
        .onAppear(){
            let ratio = Double(movieSetting.width) / Double(width)
            movieSetting.speakerImageSize = defaultImageSize * Double(movieSetting.speakerImageScale) * ratio
            
            let height = (Double(width) * Double(movieSetting.height) / Double(movieSetting.width))
            self.movieSetting.textX = Double(movieSetting.width) *  positionText.x / width
            self.movieSetting.textY = Double(movieSetting.height) * positionText.y / height

            self.movieSetting.textW = defaultW * ratio
            self.movieSetting.textH = defaultH * Double(movieSetting.height) / height
            
            for (index, element) in self.movieSetting.speakers.enumerated() {
                self.movieSetting.speakers[index].movieX =  Double(movieSetting.width) *  element.x / width
                self.movieSetting.speakers[index].movieY =  Double(movieSetting.height) * element.y / height
            }
        }
    }
}


enum EditState {
    case INIT
    case SOUND_SELECTED
    case TRASCRIBE_EXECUTED
    case SETTING_TUNED
    case MOVIE_GENERATED
}

struct SelectSoundView : View{

    @State var whisperState:WhisperState
    
    @Binding var selectedFile :URL?
    @State private var startRecording = false
    @State private var isSelectingFile = false

    
    var body: some View{
        VStack{
            HStack{
                Image(systemName:"1.circle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Text("SelectSound")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Spacer()
            }.padding()

            HStack(spacing:30) {
                Button(action: {
                    Task {
                        //await whisperState.transcribeSample()
                    }
                    isSelectingFile = true
                }){
                    VStack{
                        Image(systemName:"folder.fill")
                            .font(.system(size: 32, weight: .bold))
                            .frame(width:40,height:40)
                        //.foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                            .foregroundColor(.white)
                        Text("SelectFromFile")
                            .font(.system(size: 12, weight: .bold))
                        //.foregroundColor(Color(red:27/255, green:170/255, blue:170/255))
                            .foregroundColor(.white)
                        
                    }
                    .padding()
                    .cornerRadius(80)
                    //.shadow(radius: 3, y:3)
                }
                //.buttonStyle(.bordered)
                .frame(width:100, height:100)
                .background(Color(red:27/255, green:170/255, blue:170/255))
                //.background(.red)
                .cornerRadius(20)
                .disabled(!whisperState.canTranscribe)
                //.shadow(color:.blue,radius: 3, y:3)
                .sheet(isPresented: $isSelectingFile){
                    SelectingFileView(selectedFile: $selectedFile)
                }
                
                Button( action: {
                    self.startRecording = true
                }){
                    VStack{
                        Image(systemName:"mic.fill")
                            .font(.system(size: 32, weight: .bold))
                            .frame(width:40,height:40)
                        //.foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                            .foregroundColor(.white)
                        Text("SelectFromRecord")
                            .font(.system(size: 12, weight: .bold))
                        //.foregroundColor(Color(red:27/255, green:170/255, blue:170/255))
                            .foregroundColor(.white)
                        
                    }.padding()
                        .cornerRadius(80)
                    //.shadow(radius: 3, y:3)
                }
                //.buttonStyle(.bordered)
                .frame(width:100, height:100)
                //.background(.blue)
                .background(Color(red:27/255, green:170/255, blue:170/255))
                .cornerRadius(20)
                .disabled(!whisperState.canTranscribe)
                .sheet(isPresented:$startRecording){
                    RecordingView(selectedFile: $selectedFile)
                }
            }
            HStack{
                Image(systemName: "doc.text.below.ecg.fill")
                    .font(.system(size: 14, weight: .bold))
                    //.foregroundColor(.white.opacity(0.7))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Text("FileIs")
                    .font(.system(size: 14, weight: .bold))
                    //.foregroundColor(.white.opacity(0.7))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Text(selectedFile?.lastPathComponent ?? String(localized:"NoAudioData"))
                    .font(.system(size: 14, weight: .bold))
                    //.foregroundColor(.white.opacity(0.7))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Spacer()
            }.padding()
                .frame(width:300)
                //.background(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.2))
                .cornerRadius(10)
        }
    }
}


extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct DissmissKeyboardView : View{
    var body: some View{
        HStack {
            Spacer()
            Button(action:{
                UIApplication.shared.endEditing()
            }) {
                Text("完了")
                    .foregroundColor(.blue)
                    .font(.system(size: 18, weight: .bold))
            }
            .padding()
            //Spacer().frame(width: 8)
        }
    }
}


struct TranscribeView : View{
    @EnvironmentObject var whisperState: WhisperState

    @Binding var selectedFile:URL?

    @Binding var movieSetting:MovieSetting
    
    @State private var opacity = 0.0
    @State private var offsetY = -30.0
    
    @State private var selectedLanguage = String(localized:"DefaultSelectedLanguageSmall")
        let languages = ["English": "en", "Japanese": "ja", "Spanish": "es", "French": "fr", "German": "de"]
    
    var body: some View{
        VStack{
            HStack{
                Image(systemName:"2.circle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Text("TranscribePart")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Spacer()
            }.padding()
            VStack{
                HStack {
                    Text("Selected Language")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))

                    Spacer()
                    Picker("Select Language", selection: $selectedLanguage) {
                        ForEach(languages.keys.sorted(), id: \.self) { key in
                            Text(key).tag(self.languages[key] ?? String(localized:"DefaultSelectedLanguageSmall"))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))

                        }
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    .pickerStyle(MenuPickerStyle())
                    .padding()
                    .onChange(of:selectedLanguage){newValue in
                        movieSetting.languageSpoken = languages[selectedLanguage] ?? "ja"
                    }
                }
                .padding(.horizontal)

                Toggle(isOn: $movieSetting.knowSpeakersNum) {
                    Text("AlreadyKnownPeople")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                }
                .tint(Color(red:43/255, green: 224/255, blue:237/255))
                .padding(.horizontal)

                if movieSetting.knowSpeakersNum {
                    HStack{
                        Text("SpeakerNums")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                        Spacer()
                        HStack{
                            TextField("人数", value: $movieSetting.speakersNum, formatter: NumberFormatter())
                                .foregroundColor(.white)
                                .keyboardType(.numberPad)
                                .padding(5)
                            /*
                                .toolbar {
                                    ToolbarItemGroup(placement: .keyboard) {
                                        DissmissKeyboardView()
                                    }
                                }
                             */
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth:80)
                        .background(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.2))
                        .cornerRadius(10)
                    }
                    .padding(.horizontal)

                }
            }.padding(.horizontal)
            Button(action:{
                Task{
                    //2回目以降のためにここでreset
                    whisperState.reset()
                    
                    if movieSetting.knowSpeakersNum{
                        await whisperState.transcribeSample(url:selectedFile, minSpeakerNum: movieSetting.speakersNum, maxSpeakerNum: movieSetting.speakersNum,
                            language: movieSetting.languageSpoken
                        )
                    }else{
                        await whisperState.transcribeSample(url:selectedFile, minSpeakerNum: 1, maxSpeakerNum: 10)
                    }
                    
                    if let url = selectedFile {
                        let asset = AVURLAsset(url: url, options: nil)
                        let duration = asset.duration
                        let durationInSeconds = CMTimeGetSeconds(duration)
                        movieSetting.totalTime = durationInSeconds
                    }
                                    
                }
            }){
                HStack{
                    Image(systemName: "text.viewfinder")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    Text("Transcription")
                        .padding()
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(width:300)
                //.padding()
                .background(Color(red:27/255, green:170/255, blue:170/255))
                .cornerRadius(10)
            }
            .disabled(whisperState.modelStatus == ModelStatus.INFERRING || whisperState.modelStatus == ModelStatus.LOAD_FAILED)
        }
        .opacity(opacity)
        .offset(y:offsetY)
        .onAppear(){
            withAnimation(.easeInOut(duration: 1)){
                opacity = 1.0
                offsetY = 0.0
            }
        }
    }
}

struct EditTranscriptionView : View{
    @Binding var movieSetting:MovieSetting
    @EnvironmentObject var whisperState: WhisperState
    @State private var opacity = 0.0
    @State private var offsetY = -30.0

    var body: some View{
        VStack{
            HStack{
                Image(systemName:"3.circle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Text("EditTranscription")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Spacer()
            }.padding()
            
            //Status Zone
            if whisperState.modelStatus  == ModelStatus.NONE {
                
            }else{
                
                if(whisperState.modelStatus  == ModelStatus.LOADING){
                   HStack(spacing:10){
                       
                       ProgressView()
                       Text("LoadingStatement")
                   }
                   .frame(height:50)
                   .font(.system(size: 16, weight: .bold))
                   
                   
               }else if(whisperState.modelStatus  == ModelStatus.LOADED){
                   HStack(spacing:5){
                       Image(systemName:"checkmark.circle.fill")
                           .font(.system(size: 16, weight: .bold))
                           .frame(width:50,height:50)
                           .foregroundColor(.green)
                       
                       Text("ModelLoaded")
                           .font(.system(size: 16, weight: .bold))
                           .foregroundColor(.green)
                       
                   }
               }else if(whisperState.modelStatus  == ModelStatus.LOAD_FAILED){
                   HStack{
                       Image(systemName:"xmark")
                           .font(.system(size: 16, weight: .bold))
                       
                           .frame(width:50,height:50)
                           .foregroundColor(.red)
                       Text("LoadFailed")
                           .frame(height:50)
                           .font(.system(size: 16, weight: .bold))
                           .foregroundColor(.red)
                       
                   }
                   
               }else{
                   
               }
            }
            
            VStack{
                ScrollView {
                    if whisperState.modelStatus == ModelStatus.DIALIZATION_DONE{
                        TranscribeResultView(movieSetting:$movieSetting, transcribeDatas:$whisperState.transcrptionDatas)
                    }else if whisperState.modelStatus == ModelStatus.INFERRING ||
                                whisperState.modelStatus == ModelStatus.INFER_FINISHED ||
                                whisperState.modelStatus == ModelStatus.DIALIZATION {
                        CircleProgressView(progress: $whisperState.progress, remainTime:$whisperState.remainTime, mode:$whisperState.modelStatus)
                            .frame(width: 200, height: 200)
                            .padding(40)
                    }
                }
            }
            .frame(maxHeight:500)
            
        }
        .opacity(opacity)
        .offset(y:offsetY)
        .onAppear(){
            withAnimation(.easeInOut(duration: 1)){
                opacity = 1.0
                offsetY = 0.0
            }
        }
    }
}

struct GenerateVideoSettingView: View{
    @EnvironmentObject var voiceVoxManager : VoiceVoxManager

    @Binding var movieSetting : MovieSetting
    @Binding var startCreateVideo : Bool
    @Binding var firstCreateVideo : Bool
    
    @Binding var project : Project
    
    @State private var opacity = 0.0
    @State private var offsetY = -30.0

    @State private var isExpanded = false
    
    
    func setBackgroundImage(url:URL) -> Void {
        self.movieSetting.bgImage = url
    }

    var body: some View{
        VStack{
            HStack{
                Image(systemName:"4.circle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Text("GenerateVideo")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                Spacer()
            }.padding()
            
            VStack{
                
                HStack{
                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    Text("Video")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    Spacer()
                    if isExpanded {
                        Image(systemName:"chevron.up")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    }else{
                        Image(systemName:"chevron.down")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                    }
                }
                .padding(.vertical)
                .onTapGesture(){
                    withAnimation(.easeInOut(duration: 0.3)){
                        isExpanded.toggle()
                    }
                }
                
                if isExpanded {
                    VStack{
                        HStack{
                            Text("w")
                                .font(.system(size: 18, weight: .bold))
                            HStack{
                                TextField("width", value: $movieSetting.width, formatter: NumberFormatter())
                                    .keyboardType(.numberPad)
                                    .padding(5)
                                /*
                                    .toolbar {
                                        ToolbarItemGroup(placement: .keyboard) {
                                            DissmissKeyboardView()
                                        }
                                    }
                                 */

                            }
                            .background(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.2))
                            .cornerRadius(10)
                            //.clipShape(RoundedRectangle(cornerRadius: 10))
                            Text("h")
                                .font(.system(size: 18, weight: .bold))
                            HStack{
                                TextField("height", value: $movieSetting.height, formatter: NumberFormatter())
                                    .keyboardType(.numberPad)
                                    .padding(5)
                                /*
                                    .toolbar {
                                        ToolbarItemGroup(placement: .keyboard) {
                                            DissmissKeyboardView()
                                        }
                                    }
                                 */

                            }
                            .background(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.2))
                            .cornerRadius(10)
                            //.clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        HStack{
                            Text("FontSetting")
                                .font(.system(size: 18, weight: .bold))
                            HStack{
                                TextField("size", value: $movieSetting.fontSize, formatter: NumberFormatter())
                                    .keyboardType(.numberPad)
                                    .padding(5)
                                /*
                                    .toolbar {
                                        ToolbarItemGroup(placement: .keyboard) {
                                            DissmissKeyboardView()
                                        }
                                 
                                    }
                                 */

                            }
                            .background(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.2))
                            .cornerRadius(10)
                            Spacer()
                        }
                        HStack{
                            Text("BackgroundColorSetting")
                                .font(.system(size: 18, weight: .bold))
                            ColorPickerCircle(color:$movieSetting.bgColor)
                            Text("BackgroundImageSetting")
                                .font(.system(size: 18, weight: .bold))
                            ImagePickerSimpleContentView(filename:(project.projectName + "_bg.png") , 
                                                         callback:setBackgroundImage,
                                                         backgroundColor:UIColor(red:43/255, green: 224/255, blue:237/255, alpha:1),
                                                         overwriteImage:false)
                        }
                        HStack{
                            Text("StrokeWidthSetting")
                                .font(.system(size: 18, weight: .bold))
                            HStack{
                                TextField("size", value: $movieSetting.fontStrokeWidth, formatter: NumberFormatter())
                                    .keyboardType(.numberPad)
                                    .padding(5)
                                /*
                                    .toolbar {
                                        ToolbarItemGroup(placement: .keyboard) {
                                            DissmissKeyboardView()
                                        }
                                    }
                                 */

                            }
                            .background(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.2))
                            .cornerRadius(10)
                            //.clipShape(RoundedRectangle(cornerRadius: 10))
                            Text("StrokeColorSetting")
                                .font(.system(size: 18, weight: .bold))
                            ColorPickerCircle(color:$movieSetting.fontStrokeColor)
                            //.clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .foregroundColor(.white)
                    .padding()
                }
                
                
                DraggableImageView(movieSetting:$movieSetting).environmentObject(voiceVoxManager)
                //.frame(width: 200, height: 200, alignment: .center)
                HStack{
                    Button(action:{
                        startCreateVideo = true
                        firstCreateVideo = true
                    }){
                        Image(systemName:"square.3.layers.3d.down.right")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        Text("OutputVideoButtonLabel")
                            .padding()
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        
                    }
                    .frame(width:300)
                    .background(Color(red:27/255, green:170/255, blue:170/255))
                    .cornerRadius(10)
                }.padding()
            }.padding()
        }
        .opacity(opacity)
        .offset(y:offsetY)
        .onAppear(){
            withAnimation(.easeInOut(duration: 1)){
                opacity = 1.0
                offsetY = 0.0
            }
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Start from the bottom left
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        // Add line to the top middle
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        // Add line to the bottom right
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        // Close the path to create the third side of the triangle
        path.closeSubpath()
        return path
    }
}


struct EditView : View{
    @ObservedObject var downloadManager = DownloadManager()

    @EnvironmentObject var voiceVoxManager : VoiceVoxManager
    @StateObject var whisperState = WhisperState()

    @State private var selectedFile = URL(string:"")

    @State private var startCreateVideo = false
    @State private var firstCreateVideo = false

    @State private var project = Project()
    
    @State private var movieSetting = MovieSetting()
    
    @State private var editProject = false
    @State private var newProject = false

    @State private var editingName = ""
    
    @State private var editStatus = EditState.INIT
    
    @State private var filenums = 0
    @AppStorage("premium") var premium = false
    
    @State private var showPremium = false
    
    @State private var progress = 0.0
    @State private var downloading = false

    
    func create(){
        withAnimation{
            movieSetting = MovieSetting()
            project = Project()
            whisperState.reset()
            firstCreateVideo = false
            selectedFile = URL(string:"")
            editStatus = .INIT
        }
    }
    
    func resetFromAfterSelectedFile(){
        withAnimation{
            whisperState.reset()
            firstCreateVideo = false
            editStatus = .SOUND_SELECTED
        }
    }
    
    func save(){
        print("save project")
        updateFilenum()
        
        if !premium && filenums >= 5 {
            return
        }

        Task{
            movieSetting.transcriptions = await whisperState.transcrptionDatas
            project.audioFilename = selectedFile?.lastPathComponent ?? ""
            project.videoFilename =  project.projectName+".mp4"

            saveProject(movieSetting: movieSetting, project:project)
        }
    }
    
    func updateFilenum()
    {
        
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        var counter = 0
        
        do {
            let fileURLs = try fileManager.contentsOfDirectory(at: documentsURL, includingPropertiesForKeys: nil)
            for url in fileURLs {
                let pathExtension = url.pathExtension
                if pathExtension == "proj" {
                    counter += 1
                }
            }
        } catch {
            print("Error while enumerating files \(documentsURL.path): \(error.localizedDescription)")
        }
        
        filenums = counter
    }
    
    func setSpeakers(speakerNum:Int){
        let offset = 10.0
        let imageSize = movieSetting.speakerImageScale * movieSetting.speakerImageSize * Double(movieSetting.height) / Double(movieSetting.width)
        let sampleWidth = 300.0
        
        movieSetting.speakers = []
        
        var speakerY = sampleWidth * Double(movieSetting.height) / Double(movieSetting.width) - offset - imageSize
        if speakerNum > 2{
            speakerY = offset + imageSize
        }
        
        var speakerZoneWidth = sampleWidth - offset*2 - imageSize*2
        var speakerWidth = 0.0

        if(speakerNum > 1){
            speakerWidth = speakerZoneWidth / Double(speakerNum - 1)
        }
        
        let defaultStlyeIds = [3,2,1,0,5,4,]
        
        for i in 0..<speakerNum {
            var speaker = Speaker(image: nil, x: offset + imageSize + speakerWidth * Double(i), y:  speakerY, name: "Speaker\(i+1)")
            speaker.styleId = defaultStlyeIds[i % defaultStlyeIds.count]
            movieSetting.speakers.append(speaker)
        }
    }
    
    func tryDownload(){
        downloadManager.callback = { location in
            downloading = false
            try! whisperState.loadModel()
        }
        
        downloadManager.progressCallback = { progress in
            self.progress = progress
        }
        
        let downloadStatus = downloadManager.startDownload(from: "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin?download=true")
        if downloadStatus {
            downloading = true
        }
    }
    
    var body : some View{
        ScrollView{
            VStack {
                HStack{
                    
                    Text("AppTitle")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                        .shadow(color:Color(red:43/255, green: 224/255, blue:237/255).opacity(0.5), radius: 3, y:3)
                    
                    Spacer()
                }.padding()
                
                HStack{
                    HStack{
                        Text("ProjectLabel")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(5)
                        Spacer()
                        Button(action:{
                            updateFilenum()
                            self.newProject = true
                        }){
                            Image(systemName:"doc.badge.plus")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .padding(5)
                        }.sheet(isPresented:$newProject){
                            VStack{
                                VStack{
                                    Image(systemName:"doc.badge.plus")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(5)
                                    if !premium && filenums >= 5 {
                                        Text("PleaseDeleteProject")
                                            .font(.system(size: 18, weight: .bold))
                                    }else{
                                        Text("NewProjectCheckLabel")
                                            .font(.system(size: 18, weight: .bold))
                                        Text("NewProjectCheckLabelOK")
                                            .font(.system(size: 18, weight: .bold))
                                    }
                                }
                                .padding()
                                .foregroundColor(.white)
                                //.background(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.2))
                                //.cornerRadius(10)
                                HStack{
                                    Spacer()
                                    Button(action:{
                                        create()
                                        newProject = false
                                    }){
                                        Text("NewButonLabel")
                                            .font(.system(size: 14, weight: .bold))
                                    }
                                    .padding()
                                    .disabled(!premium && filenums >= 5)
                                    .foregroundColor(.white)
                                    .background(!premium && filenums >= 5 ?  .gray : .red)
                                    .cornerRadius(10)
                                    Button(action:{
                                        newProject = false
                                    }){
                                        Text("Cancel")
                                            .font(.system(size: 14, weight: .bold))
                                    }
                                    .padding()
                                    .foregroundColor(.white)
                                }
                                .padding()
                                Spacer()
                            }
                            .onAppear(){
                                editingName = project.projectName
                            }
                            .padding(30)
                            .presentationDetents([/*.medium*/ .fraction(0.3) ])
                            .ignoresSafeArea()
                            .background(Color(red:40/255, green:46/255, blue:69/255)).edgesIgnoringSafeArea(.all)
                            
                        }
                        
                    }
                }.padding(.horizontal)
                HStack{
                    Button(action:{
                        self.editProject = true
                    }){
                        Text(project.projectName.isEmpty ? String(localized:"NewProjectNamePlaceholder") : project.projectName)
                            .frame(minWidth:200)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(project.projectName.isEmpty ? .white.opacity(0.7) :.white)
                            .padding(5)
                        Image(systemName:"pencil")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .padding(5)
                    }.sheet(isPresented:$editProject){
                        VStack{
                            HStack{
                                TextField("Project Name", text: $editingName)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                /*
                                    .toolbar {
                                        ToolbarItemGroup(placement: .keyboard) {
                                            DissmissKeyboardView()
                                        }
                                    }
                                 */

                                //.padding(10)
                            }
                            .padding()
                            .foregroundColor(.white)
                            .background(Color(red:43/255, green: 224/255, blue:237/255).opacity(0.2))
                            .cornerRadius(10)
                            HStack{
                                Spacer()
                                Button(action:{
                                    project.projectName = editingName
                                    editProject = false
                                }){
                                    Text("Done")
                                        .font(.system(size: 14, weight: .bold))
                                }
                                .padding()
                                .foregroundColor(.white)
                                .background(.green)
                                .cornerRadius(10)
                                Button(action:{
                                    editProject = false
                                }){
                                    Text("Cancel")
                                        .font(.system(size: 14, weight: .bold))
                                }
                                .padding()
                                .foregroundColor(.white)
                            }
                            .padding()
                            Spacer()
                        }
                        .onAppear(){
                            editingName = project.projectName
                        }
                        .padding(30)
                        .presentationDetents([/*.medium*/ .fraction(0.3) ])
                        .ignoresSafeArea()
                        .background(Color(red:40/255, green:46/255, blue:69/255)).edgesIgnoringSafeArea(.all)
                        
                    }
                }.padding(.horizontal)
                
                if !premium && filenums >= 5 {
                    VStack{
                        Text("プロジェクト数が最大5個を超えています")
                            .font(.system(size: 14, weight: .bold))
                            .padding(5)
                            .foregroundColor(Color(red:249/255, green: 49/255, blue:119/255))
                        
                        Button(action: {
                            if !premium {
                                showPremium = true
                            }
                        }) {
                            HStack{
                                Image(systemName: "star.circle.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                                Text("GetPremium")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width:110)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 5)
                            //.background(Color(red:249/255, green: 49/255, blue:119/255))
                            .background(premium ? LinearGradient(gradient: Gradient(colors: [.green, .green]), startPoint: .leading, endPoint: .trailing) : LinearGradient(gradient: Gradient(colors: [Color(red:249/255, green: 49/255, blue:119/255), .pink]), startPoint: .leading, endPoint: .trailing))

                            .cornerRadius(10)
                        }.sheet(isPresented: $showPremium){
                            PremiumMemberInAppPurchaseView()
                        }
                    }
                }
                
                if whisperState.modelStatus == .LOAD_FAILED {
                    VStack{
                        Text("文字起こしモデルのロードに失敗しました。")
                            .font(.system(size: 14, weight: .bold))
                            .padding(5)
                            .foregroundColor(Color(red:249/255, green: 49/255, blue:119/255))
                        
                        if downloading {
                            HStack{
                                ProgressView( value: progress){
                                    Text("ダウンロード中...")
                                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                                } currentValueLabel: {
                                    Text(String(format: "%.0f%% Done", progress*100))
                                }
                                .progressViewStyle(LinearProgressViewStyle(tint: Color(red:43/255, green: 224/255, blue:237/255)))
                                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255))
                            }
                            .frame(width:250, height:60)
                        }else {
                            HStack{
                                Button(action:{
                                    tryDownload()
                                }){
                                    HStack{
                                        Image(systemName: "square.and.arrow.down")
                                            .font(.system(size: 18))
                                            .foregroundColor(.white)
                                        Text("ReDownload Model")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.white)
                                            .frame(width:110)
                                    }
                                    .frame(width:250)
                                    .padding(.vertical, 10)
                                    .background(.red)
                                    .cornerRadius(10)
                                }
                            }
                            .padding()
                            
                        }
                    }
                }
                
                VStack(spacing:0){
                    VStack{
                        //SoundConcatenateTestView().environmentObject(voiceVoxManager)
                        //RewardTestView()
                        
                        SelectSoundView(  whisperState: whisperState, selectedFile: $selectedFile)
                            .onChange(of: selectedFile){ newValue in
                                
                                updateFilenum()
                                
                                if !premium && filenums >= 5{
                                    return
                                }
                                
                                if project.projectName.isEmpty{
                                    if var file = selectedFile{
                                        if let url = URL(string : getUniqueFilename(path: file.deletingPathExtension().appendingPathExtension("proj"))){
                                            project.projectName = url.deletingPathExtension().lastPathComponent
                                            saveProject(movieSetting: movieSetting, project:project)
                                        }
                                    }
                                }else{
                                    save()
                                }
                                
                                if let path = newValue?.absoluteString {
                                    withAnimation{
                                        editStatus = .SOUND_SELECTED
                                    }
                                }
                            }
                    }
                    .padding(.bottom, 30)
                    .foregroundColor(editStatus == EditState.INIT ? .teal.opacity(0.2) : .none)
                    .background(editStatus == EditState.INIT ? .teal.opacity(0.2) : .clear)
                    HStack(spacing:0){
                        Triangle()
                            .fill(editStatus == EditState.INIT ? .teal.opacity(0.2) : .clear)
                            .frame(width: 40, height: 20)
                        Spacer()
                    }
                    .padding(.horizontal, 50)
                }
                
                VStack{
                    
                }.onAppear(){
                    print("Onapper to save")
                    print(whisperState.modelStatus)
                    if whisperState.modelStatus == ModelStatus.DIALIZATION_DONE {
                        save()
                    }
                }.onChange(of:whisperState.modelStatus){ newValue in
                    print("Onchange to save")
                    print(whisperState.modelStatus)
                    if whisperState.modelStatus == ModelStatus.DIALIZATION_DONE {
                        save()
                    }
                    
                    withAnimation{
                        if let path = selectedFile?.path, !path.isEmpty{
                            if whisperState.modelStatus != ModelStatus.NONE &&
                                whisperState.modelStatus != ModelStatus.LOADED{
                                if startCreateVideo{
                                    editStatus = .SETTING_TUNED
                                }else{
                                    editStatus = .TRASCRIBE_EXECUTED
                                }
                            }else{
                                editStatus = .SOUND_SELECTED
                            }
                        }else{
                            editStatus = .INIT
                        }
                    }
                }.onChange(of:startCreateVideo){ newValue in
                    print("Onchange startCreateVideo to save")
                    save()
                    withAnimation{
                        editStatus = .SETTING_TUNED
                    }
                }
                
                
                if let path = selectedFile?.path, !path.isEmpty{
                    VStack(spacing:0){
                        VStack{
                            TranscribeView(selectedFile: $selectedFile, movieSetting: $movieSetting).environmentObject(whisperState)
                                .onChange(of: movieSetting.speakersNum) { newValue in
                                    print("Update Spekaers Num")
                                    print(movieSetting.speakersNum)
                                    setSpeakers(speakerNum: movieSetting.speakersNum)
                                }
                        }
                        .padding(.bottom, 30)
                        .foregroundColor(editStatus == EditState.SOUND_SELECTED ? .teal.opacity(0.2) : .none)
                        .background(editStatus == EditState.SOUND_SELECTED ? .teal.opacity(0.2) : .clear)
                        HStack(spacing:0){
                            Triangle()
                                .fill(editStatus == EditState.SOUND_SELECTED ? .teal.opacity(0.2) : .clear)
                                .frame(width: 40, height: 20)
                            Spacer()
                        }
                        .padding(.horizontal, 50)
                    }
                    
                    if whisperState.modelStatus != ModelStatus.NONE &&
                        whisperState.modelStatus != ModelStatus.LOADED {
                        
                        VStack(spacing:0){
                            VStack{
                                EditTranscriptionView(movieSetting:$movieSetting).environmentObject(whisperState)
                                if whisperState.modelStatus == ModelStatus.DIALIZATION_DONE {
                                    GenerateVideoSettingView(movieSetting: $movieSetting, startCreateVideo:$startCreateVideo, firstCreateVideo:$firstCreateVideo, project:$project)
                                        .environmentObject(voiceVoxManager)
                                }
                            }
                            .padding(.bottom, 30)
                            .foregroundColor(editStatus == EditState.TRASCRIBE_EXECUTED ? .teal.opacity(0.2) : .none)
                            .background(editStatus == EditState.TRASCRIBE_EXECUTED ? .teal.opacity(0.2)  : .clear)
                            HStack(spacing:0){
                                Triangle()
                                    .fill(editStatus == EditState.TRASCRIBE_EXECUTED ? .teal.opacity(0.2) : .clear)
                                    .frame(width: 40, height: 20)
                                Spacer()
                            }
                            .padding(.horizontal, 50)
                        }
                        
                        if whisperState.modelStatus == ModelStatus.DIALIZATION_DONE {
                            if firstCreateVideo {
                                VStack{
                                    VideoCreateViewer(movieSetting:$movieSetting, whisperState:whisperState, project:$project, startCreateVideo:$startCreateVideo, audioFile:$selectedFile)
                                        .environmentObject(voiceVoxManager)
                                }
                                .foregroundColor(editStatus == EditState.SETTING_TUNED ? .teal.opacity(0.2) : .none)
                                .background(editStatus == EditState.SETTING_TUNED ? .teal.opacity(0.2) : .clear)
                                
                            }
                        }
                    }
                }
                
                if !premium{
                    VStack{
                        RectangleAdMobBannerView()
                    }.frame(width:350, height:350)
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    DissmissKeyboardView()
                }
            }

        }
        .onAppear(){
            if movieSetting.speakers.count == 0 {
                setSpeakers( speakerNum:2 )
            }
            
            voiceVoxManager.initVoiceVox()
            
            updateFilenum()
        }
        .task {
            
            // Using Swift Concurrency
            do {
                let customerInfo = try await Purchases.shared.customerInfo()
            } catch {
                // handle error
            }
            // Using Completion Blocks
            Purchases.shared.getCustomerInfo { (customerInfo, error) in
                if customerInfo?.entitlements["PremiumMember"]?.isActive == true {
                    premium = true
                }
            }
        }
    }
}


struct SmallCircleProgressView: View {
    @Binding var progress: Double
    
    let width = 40.0
    let height = 40.0
    let stroke = 5.0

    var body: some View {
        ZStack {
            Circle()
                .stroke(lineWidth: stroke)
                .opacity(0.3)
                .foregroundColor(Color(red:105/255, green: 214/255, blue:223/255))
                .background(progress == 1.0 ?
                            Color(red:38/255, green:172/255, blue:182/255).opacity(0.3):
                                Color.white.opacity(0)
                )
                .cornerRadius(width)
                .animation(.default)

            Circle()
                .trim(from: 0.0, to: CGFloat(progress))
                .stroke(style: StrokeStyle(lineWidth: stroke, lineCap: .round, lineJoin: .round))
                .foregroundColor(Color(red:170/255, green: 249/255, blue:255/255))
                .rotationEffect(Angle(degrees: 270.0))
                .animation(.linear)
                .overlay(
                    Circle()
                        .trim(from: -0.01, to: CGFloat(progress) + (progress != 0 ?  0.03: 0.0))
                        .stroke(Color(red:43/255, green: 224/255, blue:237/255), lineWidth: stroke*1.2)
                        .rotationEffect(Angle(degrees: 265.0))
                        .blur(radius: stroke*0.3)
                        .animation(.linear)
                        //.opacity(0.8)
                )
            
            VStack{
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
            }
        }.frame(width:width, height:height)
    }
}

struct VoiceModelButton : View{
    @ObservedObject var downloadManager = DownloadManager()
    @EnvironmentObject var voiceVoxManager : VoiceVoxManager
    @EnvironmentObject var interstitial : Interstitial
    //@EnvironmentObject var reward : Reward

    @State var credit : VoiceData
    @State var hasId  = false
    @State var callback : (Int,URL?)->Void
    
    @State var downloading = false
    @State var progress = 0.0
    
    @State var withDummy = false

    @AppStorage("premium") var premium = false

    func tryDownload(){
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destinationURL = documentsDirectory.appendingPathComponent(credit.fileName)

        withDummy = false
        progress = 0.0

        if FileManager.default.fileExists(atPath: destinationURL.path) || credit.fileName == "0.vvm" {
            startDummyDownload(styleId:credit.styleID)
        } else {
            downloadManager.callback = { location in
                print(location)
                print(credit.styleID)
                callback(credit.styleID, destinationURL)
                downloading = false
            }
            
            downloadManager.progressCallback = { progress in
                self.progress = progress
            }
            
            let downloadStatus = downloadManager.startDownload(from: "https://github.com/VOICEVOX/voicevox_fat_resource/raw/main/core/model/"+credit.fileName)
            if downloadStatus {
                downloading = true
            }
        }
    }
    
    func startDummyDownload(styleId:Int) {
        withDummy = true
        downloading = true
        
        // Simulate a 5-second download process
        let totalSteps = 50
        let stepDuration = 0.1
        
        for step in 1...totalSteps {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(step) * stepDuration) {
                progress = Double(step) / Double(totalSteps)
                if step == totalSteps {
                    downloading = false
                    withDummy = false
                    callback(styleId , nil)
                }
            }
        }
    }
    
    var body: some View{
        HStack{
            Text("\(credit.speakerName)(\(credit.styleName))")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))

            
            Spacer()
            HStack{
                if !hasId {
                    if downloadManager.downloadData {
                        if premium {
                            ArbitraryTalkSpeaker(styleId: credit.styleID).environmentObject(voiceVoxManager)
                        }else{
                            SampleVoiceSpeaker(styleId: credit.styleID).environmentObject(voiceVoxManager)
                        }
                    }else {
                        if downloading {
                            ZStack{
                                if withDummy {
                                    SmallCircleProgressView(progress: $progress)
                                }else{
                                    SmallCircleProgressView(progress: $progress)
                                }
                            }
                            .frame(width:40, height:40)
                        }else{
                            Button(action:{
                                
                                /*
                                if(!premium && reward.rewardLoaded){
                                    reward.ShowReward( callback: tryDownload )
                                }else{
                                    tryDownload()
                                }
                                 */
                                
                                if(!premium && interstitial.interstitialAdLoaded){
                                    interstitial.presentInterstitial( callback: tryDownload)
                                }else{
                                    tryDownload()
                                }

                            }){
                                Image(systemName:"square.and.arrow.down")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }  
                            //.disabled(!premium && !reward.rewardLoaded)
                            .disabled(!premium && !interstitial.interstitialAdLoaded)
                        }
                    }
                }else{
                    if premium {
                        ArbitraryTalkSpeaker(styleId: credit.styleID).environmentObject(voiceVoxManager)
                    }else{
                        SampleVoiceSpeaker(styleId: credit.styleID).environmentObject(voiceVoxManager)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .frame(width:70)
        }
    }
}

struct VoiceListView: View{
    @ObservedObject var interstitial = Interstitial()
    //@ObservedObject var reward = Reward()

    @EnvironmentObject var voiceVoxManager : VoiceVoxManager
    @State private var dictArray: [String: Bool] = ["1": true, "2":true, "3": true, "4":true, "5": true]
    @AppStorage("premium") var premium = false
    
    @State private var showPremium = false

    func hasId(styleID:Int) -> Bool{
        if let has = dictArray[String(styleID)]{
            return true
        }
        return false
    }
    
    func doneDownload(styleId:Int, newModelFile:URL?)->Void{
        self.dictArray[String(styleId)] = true
        saveDictArray()
        
        if let url = newModelFile {
            voiceVoxManager.loadModel(modelURL: url)
        }
        
    }
    
    var body: some View{
        ScrollView{
            VStack{
                HStack{
                    Image(systemName: "speaker.wave.2.bubble.left.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                    Text("Voice Model Lists")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                    Spacer()
                    
                    
                    Button(action: {
                        if !premium {
                            showPremium = true
                        }
                    }) {
                        HStack{
                            if premium {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                                Text("Premium")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                                    .frame(width:100)
                            }else{
                                Image(systemName: "star.circle.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                                Text("GetPremium")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                                    .frame(width:110)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 6)
                        //.background(Color(red:249/255, green: 49/255, blue:119/255))
                        .background(premium ? LinearGradient(gradient: Gradient(colors: [.green, .green]), startPoint: .leading, endPoint: .trailing) : LinearGradient(gradient: Gradient(colors: [Color(red:249/255, green: 49/255, blue:119/255), .pink]), startPoint: .leading, endPoint: .trailing))

                        .cornerRadius(10)
                    }.sheet(isPresented: $showPremium){
                        PremiumMemberInAppPurchaseView()
                    }
                    
                }
                ForEach(creditsData) { credit in
                    if hasId(styleID:credit.styleID){
                        VoiceModelButton(credit: credit, hasId: true,
                                         callback:doneDownload
                        ).environmentObject(voiceVoxManager)
                            .environmentObject(interstitial)
                            //.environmentObject(reward)
                    }else{
                        VoiceModelButton(credit: credit, hasId: false,
                                         callback:doneDownload
                        ).environmentObject(voiceVoxManager)
                            .environmentObject(interstitial)
                            //.environmentObject(reward)
                    }
                }
            }
        }.onAppear(){
            loadDictArray()
            if(!premium){
                interstitial.loadInterstitial()
                //reward.LoadReward()
            }
        }
    }
    
    func saveDictArray() {
        print("Save Dict")
        print(dictArray)
          if let data = try? JSONSerialization.data(withJSONObject: dictArray, options: []) {
              UserDefaults.standard.set(data, forKey: "voiceModels")
          }
      }

      func loadDictArray() {
          if let data = UserDefaults.standard.data(forKey: "voiceModels") {
              if let loadedDictArray = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Bool] {
                  dictArray = loadedDictArray
              }
          }
      }
}

struct FirstLaunchView :View{
    @ObservedObject var downloadManager = DownloadManager()
    @AppStorage("premium") var premium = false
    @AppStorage("FirstLaunch") var firstLaunch = true

    @State private var progress = 0.0
    @State private var count = 0
    @State private var downloading = false

    let descriptions = [
        String(localized:"Seshatでの作り方を紹介!"),
        String(localized:"Point1 : まず会話の音声を録音または選択!"),
        String(localized: "Point2 : 自動で音声を認識!もし間違ってたら修正!"),
        String(localized:"Point3 : 動画の設定や音声の設定をしたら出力!"),
        String(localized:"Point4 : オフラインでも実行できます!"),
        String(localized:"Point5 : 音声モデルタブで好きな音声をダウンロード!"),
        String(localized:"Point6 : プロジェクトで過去の動画を確認!共有!"),
        String(localized:"Point7 : 動画サイズや背景画像は変更可能!"),
        String(localized: "Point8 : プレミアム会員にするともっと自由に!")
    ]
    func tryDownload(){
        downloadManager.callback = { location in
            print(location)
            downloading = false
            withAnimation {
                firstLaunch = false
            }
        }
        
        downloadManager.progressCallback = { progress in
            self.progress = progress
        }
        
        let downloadStatus = downloadManager.startDownload(from: "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin?download=true")
        if downloadStatus {
            downloading = true
        }
    }
    
    
    var body: some View{
        ZStack{
            /*
             Image("Splash")
             .resizable()
             .aspectRatio(contentMode: .fill)
             .frame(maxWidth: .infinity, maxHeight: .infinity)
             .edgesIgnoringSafeArea(.all)
             .opacity(0.6) // 透明度を設定
             .blur(radius: 20) // ぼかしを追加
             */
            VStack{
                Spacer()
                HStack{
                    Spacer()
                    Image("Splash") // ロゴ画像を表示します
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .cornerRadius(30)
                        .shadow(radius:3, y:3)
                    Spacer()
                }
                VStack{
                    Text("Seshat")
                        .foregroundColor(.white)
                        .font(.system(size: 24, weight: .bold, design: .serif))
                        .font(.custom("NotoSerifJP-Bold", size: 24))
                    Text("AI動画作成アプリSeshat")
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .bold, design: .serif))
                }
                .padding()
                Spacer()
                
                if downloading {
                    ZStack{
                        VStack{
                            HStack{
                                HStack{
                                    Text("Seshat Point!")
                                        .foregroundColor(.white)
                                        .font(.system(size: 12, weight: .bold, design: .serif))
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 3)
                                .background(.pink.opacity(0.5))
                                .cornerRadius(10)
                                .offset(x:-15, y:-15)
                                Spacer()
                            }
                            Spacer()
                        }
                        
                        if count % 2 == 0{
                            Text(descriptions[count % descriptions.count])
                                .foregroundColor(Color(red:30/255, green:36/255, blue:49/255))
                                .font(.system(size: 14, weight: .bold, design: .serif))
                                .transition(.opacity) // opacityアニメーションを適用
                        }else{
                            Text(descriptions[count % descriptions.count])
                                .foregroundColor(Color(red:30/255, green:36/255, blue:49/255))
                                .font(.system(size: 14, weight: .bold, design: .serif))
                                .transition(.opacity) // opacityアニメーションを適用
                        }
                    }
                    .padding()
                    .frame(width:300, height:100)
                    .background(.white.opacity(0.3))
                    .cornerRadius(10)
                    .shadow(color:.white.opacity(0.3), radius:5, y:5)
                    .onAppear {
                        // 1秒ごとにカウントダウン
                        Timer.scheduledTimer(withTimeInterval: 7.0, repeats: true) { timer in
                            withAnimation (.easeInOut(duration:2.0)){
                                self.count += 1
                            }
                            if !downloading {
                                // カウントダウン終了時にアニメーションを停止
                                timer.invalidate()
                            }
                        }
                    }
                }
                
                Text("まず初めにデータをダウンロードします.約500MBほどあるため、Wifi環境でのダウンロードをお勧めします")
                    .padding()
                    .frame(maxWidth:300)
                    .foregroundColor(Color(red:30/255, green:36/255, blue:49/255))
                //.background(.black.opacity(0.3))
                    .font(.system(size: 14, weight: .bold, design: .serif))
                    .cornerRadius(10)
                
                if downloading {
                    HStack{
                        ProgressView( value: progress){
                            Text("ダウンロード中...")
                                .foregroundColor(Color(red:30/255, green:36/255, blue:49/255))
                        } currentValueLabel: {
                            Text(String(format: "%.0f%% Done", progress*100))
                        }
                        .progressViewStyle(LinearProgressViewStyle(tint: Color(red:30/255, green:36/255, blue:49/255)))
                        .foregroundColor(Color(red:30/255, green:36/255, blue:49/255))
                        
                    }
                    .frame(width:250, height:60)
                }else {
                    HStack{
                        Button(action:{
                            tryDownload()
                        }){
                            Text("ダウンロード開始")
                                .foregroundColor(.white)
                                .font(.system(size: 18, weight: .bold, design: .serif))
                        }
                        .padding()
                        .frame(width:250)
                        .background(Color(red:27/255, green:170/255, blue:170/255))
                        .cornerRadius(10)
                    }
                    .padding()
                    
                    HStack{
                        Button(action:{
                            withAnimation {
                                firstLaunch = false
                            }
                        }){
                            Text("Skip")
                                .foregroundColor(.white)
                                .font(.system(size: 18, weight: .bold, design: .serif))
                        }
                        .padding()
                        .frame(width:250)
                        .background(Color.clear) // Set the background to be transparent
                        //.background(Color(red:27/255, green:170/255, blue:170/255))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10) // Define the shape with the same corner radius
                                .stroke(Color.white, lineWidth: 2) // Add a border line with the desired color and line width
                        )
                    }
                    .padding()
                    
                }
                Spacer()
            }
            .padding()
            .background(/*.teal.opacity(0.7)*/
                LinearGradient(gradient: Gradient(colors: [.teal.opacity(0.7), .teal.opacity(0.2)]), startPoint: .leading, endPoint: .trailing)
            )
            .edgesIgnoringSafeArea(.all)
            .transition(.opacity)
        }
    }
}

struct SeshatMainTabView : View{
    @ObservedObject var voiceVoxManager = VoiceVoxManager()
    
    @State private var selectedTab = 0

    @AppStorage("premium") var premium = false

    var body : some View{
        VStack{
            TabView (selection: $selectedTab){
                EditView().environmentObject(voiceVoxManager)
                //.padding()
                    .background(Color(red:30/255, green:36/255, blue:49/255))
                    .foregroundColor(.black)
                    .tabItem {
                        Image(systemName: "hammer.fill")
                            .foregroundColor(.white)
                        Text("Edit")
                            .foregroundColor(.white)
                    }
                    .tag(0)
                FileViewerView()
                    .padding()
                    .background(Color(red:30/255, green:36/255, blue:49/255))
                    .tabItem {
                        Image(systemName: "play.square.stack.fill")
                            .foregroundColor(.white)
                        Text("Videos")
                            .foregroundColor(.white)
                    }
                    .tag(1)
                VoiceListView().environmentObject(voiceVoxManager)
                    .padding()
                    .background(Color(red:30/255, green:36/255, blue:49/255))
                    .tabItem {
                        Image(systemName: "speaker.wave.2.bubble.left.fill")
                            .foregroundColor(.white)
                        Text("Voice")
                            .foregroundColor(.white)
                    }
                    .tag(2)
                
                
                SettingView()
                //.padding()
                //.background(Color(red:30/255, green:36/255, blue:49/255))
                    .tabItem {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.white)
                        Text("Setting")
                            .foregroundColor(.white)
                    }
                    .tag(3)
                
            }
            .tint(.white)
            .background(.black)
            .foregroundColor(.black)
            if !premium{
                VStack{
                    AdMobBannerView()
                }.frame(height:50)
            }
        }
    }
}


struct ContentView: View {
    @State private var isActive = false
    
    @AppStorage("FirstLaunch") var firstLaunch = true
    @AppStorage("premium") var premium = false


    
    init(){
        UITabBar.appearance().backgroundColor = UIColor(red:30/255, green:36/255, blue:49/255, alpha:1)
        UITabBar.appearance().unselectedItemTintColor = UIColor.gray
        //UITabBar.appearance().tintColor = UIColor(red:255/255, green:255/255, blue:255/255, alpha:1)
    }
    
    var body: some View {
        ZStack{
            if(isActive){
                if firstLaunch {
                    FirstLaunchView()
                }else{
                    SeshatMainTabView()
                }
            } else {
                // スプラッシュスクリーン
                HStack{
                    Spacer()
                    VStack {
                        Spacer()
                        Image("Splash") // ロゴ画像を表示します
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .cornerRadius(30)
                            .shadow(radius:3, y:3)
                        Text("Seshat")
                            .foregroundColor(.white)
                            .font(.system(size: 24, weight: .bold, design: .serif))
                            .font(.custom("NotoSerifJP-Bold", size: 24))
                        Text("AppSubtitle")
                            .foregroundColor(Color(red:43/255, green: 224/255, blue:237/255).opacity(1))
                            .font(.system(size: 12, weight: .bold, design: .serif))
                        Spacer()
                    }
                    Spacer()
                }
                .foregroundColor(Color(red:30/255, green:36/255, blue:49/255))
                .background(Color(red:30/255, green:36/255, blue:49/255).edgesIgnoringSafeArea(.all))
                .transition(.scale)
                .onAppear {
                    /*
                    let fileManager = FileManager.default
                    let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]

                    print(documentsURL)
                    
                    premium = true
                    firstLaunch=false
                     */

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        withAnimation {
                            isActive = true
                        }
                        
                    }
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
