import Foundation
import CryptoKit
import Security

enum ReleaseCheck {
    #if AP_SIGNED_RELEASE
    // ReleasePaths.files is compiled from ReleaseFiles.txt, never supplied by the installed user.
    static let publisher="BC5OsnBiToaXj1kcQZgafVPq520+cdEbrRlMnlZraeV7LxtfHgThNfftS2EfXwvAFzHFvm2c5AN4IifWEAlE8pg="
    static func read(_ file:URL, max:Int) throws -> Data {
        let info = try file.resourceValues(forKeys:[.isRegularFileKey,.isSymbolicLinkKey,.fileSizeKey])
        guard file.resolvingSymlinksInPath().path==file.path, info.isSymbolicLink==false,
              info.isRegularFile==true, let size=info.fileSize, size<=max else {throw JPError(L(.badRelease))}
        let data=try Data(contentsOf:file)
        guard data.count==size else {throw JPError(L(.badRelease))}
        return data
    }
    static func verify() throws -> Bool {
        let url=Bundle.main.bundleURL.resolvingSymlinksInPath()
        let dir=url.appendingPathComponent("Contents")
        let manifest=dir.appendingPathComponent("Resources/Release.manifest")
        let data=try read(manifest,max:32768)
        let sig=try read(manifest.appendingPathExtension("sig"),max:64)
        guard sig.count==64, let x963=Data(base64Encoded:publisher) else {return false}
        let key=try P256.Signing.PublicKey(x963Representation:x963)
        guard key.isValidSignature(try P256.Signing.ECDSASignature(rawRepresentation:sig),for:data) else {return false}
        var expected="AP-INTL-ES256-V1\t2.3.2\t14\tmac-arm64\tjp\n"
        for path in ReleasePaths.files {
            let contents=try read(dir.appendingPathComponent(path),max:128*1024*1024)
            let hash=SHA256.hash(data:contents).map{String(format:"%02x",$0)}.joined()
            expected+="\(path)\t\(contents.count)\t\(hash)\n"
        }
        guard Data(expected.utf8)==data else {return false}
        var code:SecStaticCode?
        guard SecStaticCodeCreateWithPath(url as CFURL,[],&code)==errSecSuccess,
              let bundle=code else {return false}
        return SecStaticCodeCheckValidity(bundle,[],nil)==errSecSuccess
    }
    #endif

    static func requireValid() throws {
        #if AP_SIGNED_RELEASE
        guard (try? verify())==true else {throw JPError(L(.badRelease))}
        #endif
    }
}
