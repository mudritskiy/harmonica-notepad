//
//  MidiNotePlayer.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 28.05.2025.
//

import AudioToolbox
import AVFoundation

final class MidiNotePlayer {
    // MARK: - Properties
    private let _audioEngine = AVAudioEngine()
    private let _samplerNode = AVAudioUnitSampler()
    private let _sampleRate: Double = 44100
    private let _lowLatencyBufferDuration: TimeInterval = 0.005

    // MARK: - Init
    init() {
        _setupAudioEngine()
    }

    deinit {
        _audioEngine.stop()
    }

    func play(note: HarmonicaNote, channel: UInt8 = 0) {
        _samplerNode.startNote(note.midiNote, withVelocity: note.velocity, onChannel: channel)
    }

    func stop(note: HarmonicaNote, channel: UInt8 = 0) {
        _samplerNode.stopNote(note.midiNote, onChannel: channel)
    }

    // MARK: - Private
    private func _setupAudioEngine() {
        _audioEngine.attach(_samplerNode)

        let format = AVAudioFormat(standardFormatWithSampleRate: _sampleRate, channels: 2)
        try? _configureAudioSession()

        do {
            try _audioEngine.connectNode(_samplerNode, to: _audioEngine.mainMixerNode, format: format)
            try _audioEngine.start()
        } catch {
            return
        }

        _loadSoundFont()
    }

    private func _configureAudioSession() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try audioSession.setPreferredSampleRate(_sampleRate)
        try audioSession.setPreferredIOBufferDuration(_lowLatencyBufferDuration)
        try audioSession.setActive(true)
    }

    private func _loadSoundFont() {
        // https://musical-artifacts.com/artifacts/2633
        guard let soundFontUrl = Bundle.main.url(forResource: "harmonica_basic_soundfont", withExtension: "sf2") else {
            return
        }

        do {
            try _samplerNode.loadSoundBankInstrument(
                at: soundFontUrl,
                program: 0,
                bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
                bankLSB: UInt8(kAUSampler_DefaultBankLSB)
            )
        } catch {
            try? _samplerNode.loadAudioFiles(at: [soundFontUrl])
        }
    }
}
