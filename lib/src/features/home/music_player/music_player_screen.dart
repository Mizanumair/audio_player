import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/percent_indicator.dart'; // Add this package
import 'music_player_provider.dart';

class CustomMusicPlayer extends StatelessWidget {
  const CustomMusicPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MusicPlayerProvider>(context);
    final progress = provider.duration.inSeconds == 0
        ? 0.0
        : provider.position.inSeconds / provider.duration.inSeconds;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 5.h,
            width: 60.w,
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),

          // 🎵 Circular Image + Circular Slider
          SizedBox(
            height: 270.h,
            width: 270.h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularPercentIndicator(
                  radius: 135.h,
                  lineWidth: 6.w,
                  startAngle: 180.0,
                  percent: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.grey[300]!,
                  progressColor: Colors.blueAccent,
                  circularStrokeCap: CircularStrokeCap.round,
                ),
                ClipOval(
                  child: Image.network(
                    provider.currentCover,
                    height: 230.h,
                    width: 230.h,
                    fit: BoxFit.cover,
                  ),
                ),
                GestureDetector(
                  onTap: () =>
                  provider.isPlaying ? provider.pause() : provider.resume(),
                  child: Container(
                    height: 70.h,
                    width: 70.h,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blueAccent.withOpacity(0.4),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      provider.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 42.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Slider(
            activeColor: Colors.blueAccent,
            value: provider.position.inSeconds.toDouble()
                .clamp(0.0, provider.duration.inSeconds.toDouble() == 0 ? 1.0 : provider.duration.inSeconds.toDouble()),
            max: provider.duration.inSeconds.toDouble() == 0
                ? 1.0
                : provider.duration.inSeconds.toDouble(),
            onChanged: (val) => provider.seekTo(val),
          ),
          // 🎶 Title and Speed Control
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  provider.currentTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ),
              DropdownButton<double>(
                value: provider.speed,
                underline: const SizedBox(),
                items: [0.5, 1.0, 1.5, 2.0]
                    .map((s) => DropdownMenuItem(
                    value: s,
                    child: Text('${s}x', style: TextStyle(fontSize: 14.sp))))
                    .toList(),
                onChanged: (v) {
                  if (v != null) provider.changeSpeed(v);
                },
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // ⏱ Time Display
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_format(provider.position)),
              Text(_format(provider.duration)),
            ],
          ),
          SizedBox(height: 10.h),

          // 🎚 Control Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous, size: 35),
                onPressed: provider.previous,
              ),
              IconButton(
                icon: const Icon(Icons.replay_10, size: 32),
                onPressed: provider.skipBackward10,
              ),
              IconButton(
                icon: const Icon(Icons.forward_10, size: 32),
                onPressed: provider.skipForward10,
              ),
              IconButton(
                icon: const Icon(Icons.skip_next, size: 35),
                onPressed: provider.next,
              ),
            ],
          ),
          SizedBox(height: 15.h),
        ],
      ),
    );
  }

  String _format(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    return "${twoDigits(d.inMinutes)}:${twoDigits(d.inSeconds.remainder(60))}";
  }
}
