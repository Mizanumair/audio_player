import 'dart:ui';

import 'package:audio_player/src/features/home/music_player/music_player_provider.dart';
import 'package:audio_player/src/features/home/music_player/music_player_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final player = Provider.of<MusicPlayerProvider>(context);
    if (player.currentSong == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: EdgeInsets.only(top: 16.h, left: 16.w, right: 16.w, bottom: 32.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.05),
                    Colors.white.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
                border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.w),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12.r, offset: Offset(0, -6.h))],
              ),
              child: ChangeNotifierProvider.value(
                value: player,
                child: const CustomMusicPlayer(),
              ),
            ),
          ),
        ),
      ),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: EdgeInsets.all(12.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.15),
                    Colors.white.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.w),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10.r, offset: Offset(0, 4.h))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: Image.network(player.currentCover, width: 55.w, height: 55.h, fit: BoxFit.cover),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          player.currentTitle,
                          style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: Icon(Icons.skip_previous_rounded, color: Colors.white, size: 28.sp), onPressed: player.previous),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(50.r),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                              child: IconButton(
                                icon: Icon(player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 34.sp),
                                onPressed: player.togglePlayPause,
                              ),
                            ),
                          ),
                          IconButton(icon: Icon(Icons.skip_next_rounded, color: Colors.white, size: 28.sp), onPressed: player.next),
                        ],
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6.r),
                      overlayShape: RoundSliderOverlayShape(overlayRadius: 12.r),
                    ),
                    child: Slider(
                      activeColor: Colors.white,
                      inactiveColor: Colors.white24,
                      value: player.position.inSeconds.clamp(0, player.duration.inSeconds).toDouble(),
                      min: 0,
                      max: player.duration.inSeconds.toDouble() == 0 ? 1.0 : player.duration.inSeconds.toDouble(),
                      onChanged: player.seekTo,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(player.position), style: TextStyle(color: Colors.white70, fontSize: 12.sp)),
                        Text(_formatDuration(player.duration), style: TextStyle(color: Colors.white70, fontSize: 12.sp)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }
}