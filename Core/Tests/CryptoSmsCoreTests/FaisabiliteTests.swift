// CRYPTO SMS — faisabilité : session PQXDH entre deux identités, libsignal Swift officielle.
import XCTest
import LibSignalClient
@testable import CryptoSmsCore

final class FaisabiliteTests: XCTestCase {
    func testSessionPQXDHEntreDeuxIdentites() throws {
        let aliceAddress = try ProtocolAddress(name: "alice", deviceId: 1)
        let bobAddress = try ProtocolAddress(name: "bob", deviceId: 1)
        let aliceStore = InMemorySignalProtocolStore()
        let bobStore = InMemorySignalProtocolStore()

        let bobPreKey = PrivateKey.generate()
        let bobSignedPreKey = PrivateKey.generate()
        let bobKyber = KEMKeyPair.generate()
        let bobIdentity = try bobStore.identityKeyPair(context: NullContext())
        let spkSig = bobIdentity.privateKey.generateSignature(message: bobSignedPreKey.publicKey.serialize())
        let kyberSig = bobIdentity.privateKey.generateSignature(message: bobKyber.publicKey.serialize())

        let bundle = try PreKeyBundle(
            registrationId: try bobStore.localRegistrationId(context: NullContext()), deviceId: 1,
            prekeyId: 7, prekey: bobPreKey.publicKey,
            signedPrekeyId: 9, signedPrekey: bobSignedPreKey.publicKey, signedPrekeySignature: spkSig,
            identity: bobIdentity.identityKey,
            kyberPrekeyId: 11, kyberPrekey: bobKyber.publicKey, kyberPrekeySignature: kyberSig)
        try processPreKeyBundle(bundle, for: bobAddress, ourAddress: aliceAddress, sessionStore: aliceStore, identityStore: aliceStore, context: NullContext())

        try bobStore.storePreKey(PreKeyRecord(id: 7, privateKey: bobPreKey), id: 7, context: NullContext())
        try bobStore.storeSignedPreKey(SignedPreKeyRecord(id: 9, timestamp: 0, privateKey: bobSignedPreKey, signature: spkSig), id: 9, context: NullContext())
        try bobStore.storeKyberPreKey(KyberPreKeyRecord(id: 11, timestamp: 0, keyPair: bobKyber, signature: kyberSig), id: 11, context: NullContext())

        let msg = try signalEncrypt(message: Array("message fictif".utf8), for: bobAddress, localAddress: aliceAddress, sessionStore: aliceStore, identityStore: aliceStore, context: NullContext())
        XCTAssertEqual(msg.messageType, .preKey)
        let pre = try PreKeySignalMessage(bytes: msg.serialize())
        let plain = try signalDecryptPreKey(message: pre, from: aliceAddress, localAddress: bobAddress, sessionStore: bobStore, identityStore: bobStore,
                                            preKeyStore: bobStore, signedPreKeyStore: bobStore, kyberPreKeyStore: bobStore, context: NullContext())
        XCTAssertEqual(String(decoding: plain, as: UTF8.self), "message fictif")
        print("FAISABILITE : session PQXDH établie et message déchiffré avec libsignal \(CryptoSmsCoreInfo.libsignalVersion)")
    }
}
