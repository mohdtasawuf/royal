import 'dart:typed_data';
import 'dart:math';

class SoundGenerator {
  static const int sampleRate = 44100;

  static Uint8List generateSineWave({required double frequency, required double duration}) {
    final numSamples = (duration * sampleRate).toInt();
    final data = ByteData(numSamples * 2 + 44); // 16-bit + header

    _writeWavHeader(data, numSamples * 2, sampleRate);

    final amplitude = 32000;
    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final sample = (amplitude * sin(2 * pi * frequency * t)).toInt();
      data.setInt16(44 + i * 2, sample, Endian.little);
    }

    return data.buffer.asUint8List();
  }

  static Uint8List generateSlide({required double startFreq, required double endFreq, required double duration}) {
    final numSamples = (duration * sampleRate).toInt();
    final data = ByteData(numSamples * 2 + 44);

    _writeWavHeader(data, numSamples * 2, sampleRate);

    final amplitude = 32000;
    for (int i = 0; i < numSamples; i++) {
        final t = i / numSamples;
        final freq = startFreq + (endFreq - startFreq) * t;
        final phase = 2 * pi * freq * (i / sampleRate);
        final sample = (amplitude * sin(phase)).toInt();
        data.setInt16(44 + i * 2, sample, Endian.little);
    }
    
    return data.buffer.asUint8List();
  }
  
  static Uint8List generateImpact({required double duration}) {
     // Noise for impact
    final numSamples = (duration * sampleRate).toInt();
    final data = ByteData(numSamples * 2 + 44);
    _writeWavHeader(data, numSamples * 2, sampleRate);
    
    final rnd = Random();
    for (int i = 0; i < numSamples; i++) {
        final decay = 1.0 - (i / numSamples);
        final sample = ((rnd.nextDouble() * 2 - 1) * 32000 * decay).toInt();
        data.setInt16(44 + i * 2, sample, Endian.little);
    }
    return data.buffer.asUint8List();
  }

  static void _writeWavHeader(ByteData data, int dataSize, int sampleRate) {
    // RIFF
    data.setUint8(0, 0x52); // R
    data.setUint8(1, 0x49); // I
    data.setUint8(2, 0x46); // F
    data.setUint8(3, 0x46); // F
    data.setUint32(4, 36 + dataSize, Endian.little);
    // WAVE
    data.setUint8(8, 0x57); // W
    data.setUint8(9, 0x41); // A
    data.setUint8(10, 0x56); // V
    data.setUint8(11, 0x45); // E
    // fmt 
    data.setUint8(12, 0x66); // f
    data.setUint8(13, 0x6d); // m
    data.setUint8(14, 0x74); // t
    data.setUint8(15, 0x20); // space
    data.setUint32(16, 16, Endian.little); // Chunk size
    data.setUint16(20, 1, Endian.little); // Format (PCM)
    data.setUint16(22, 1, Endian.little); // Channels (1)
    data.setUint32(24, sampleRate, Endian.little); // Sample rate
    data.setUint32(28, sampleRate * 2, Endian.little); // Byte rate
    data.setUint16(32, 2, Endian.little); // Block align
    data.setUint16(34, 16, Endian.little); // Bits per sample
    // data
    data.setUint8(36, 0x64); // d
    data.setUint8(37, 0x61); // a
    data.setUint8(38, 0x74); // t
    data.setUint8(39, 0x61); // a
    data.setUint32(40, dataSize, Endian.little);
  }
}
