import 'dart:ui';
import 'package:audio_player/src/features/home/music_player/music_player_provider.dart';
import 'package:audio_player/src/features/home/music_player/music_player_screen.dart';
import 'package:audio_player/src/features/home/widget/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'home_provider.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeProvider()..getMusic()),
        ChangeNotifierProvider(create: (_) => MusicPlayerProvider()),
      ],
      child: Consumer2<HomeProvider, MusicPlayerProvider>(
        builder: (context, homeProvider, player, _) {
          if (homeProvider.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return SafeArea(
            child: Scaffold(
              floatingActionButton: FloatingActionButton(
                backgroundColor: Colors.white24,
                child: Icon(Icons.timer, color: Colors.white, size: 28.sp),
                onPressed: () => _showSleepTimerDialog(context, player),
              ),
              body: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF6A11CB),
                          Color(0xFF2575FC),
                          Color(0xFFFF6A00),
                          Colors.black,
                          Colors.black,
                        ],
                      ),
                    ),
                    child: ListView.builder(
                      padding: EdgeInsets.only(top: 16.h, bottom: 220.h),
                      itemCount: homeProvider.audioList.length,
                      itemBuilder: (context, i) {
                        final audio = homeProvider.audioList[i].audio!;
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            gradient: LinearGradient(
                                colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)]),
                            boxShadow: [
                              BoxShadow(color: Colors.black26, blurRadius: 8.r, offset: Offset(0, 4.h))
                            ],
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.all(12.h),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: Image.network(audio.coverImage, width: 60.w, height: 60.h, fit: BoxFit.cover),
                            ),
                            title: Text(audio.title,
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16.sp)),
                            subtitle: Text(homeProvider.audioList[i].userName,
                                style: TextStyle(color: Colors.white70, fontSize: 13.sp)),
                            onTap: () {
                              final playlist = homeProvider.audioList.map((e) {
                                final a = e.audio!;
                                return {'title': a.title, 'cover': a.coverImage, 'url': a.audioUrl};
                              }).toList();
                              player.setPlaylist(playlist, i);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: EdgeInsets.all(16.w),
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF2575FC), Color(0xFF6A11CB)]),
                        borderRadius: BorderRadius.circular(24.r),
                        boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 12.r, offset: Offset(0, 6.h))],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // ✅ Auto Play Next Toggle outside MiniPlayer
                          Consumer<MusicPlayerProvider>(
                            builder: (context, player, _) {
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Auto Play Next", style: TextStyle(color: Colors.white70, fontSize: 14.sp)),
                                  Switch(
                                    value: player.autoPlay,
                                    onChanged: (v) {
                                      player.setAutoPlay(v);
                                    },
                                  ),

                                ],
                              );
                            },
                          ),
                          if (player.sleepRemaining != null)
                            Text(
                              "Music stops in ${player.sleepRemaining!.inMinutes.remainder(60).toString().padLeft(2,'0')}:${player.sleepRemaining!.inSeconds.remainder(60).toString().padLeft(2,'0')}",
                              style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                            ),
                          const MiniPlayer(), // MiniPlayer below toggle
                        ],
                      ),
                    ),
                  )

                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSleepTimerDialog(BuildContext context, MusicPlayerProvider player) {
    int selectedMinutes = 1;

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: EdgeInsets.all(20.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.white.withOpacity(0.05), Colors.white.withOpacity(0.1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.w),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12.r, offset: Offset(0, 6.h))],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("Set Sleep Timer",
                        style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.w600)),
                    SizedBox(height: 16.h),
                    SizedBox(
                      height: 120.h,
                      child: StatefulBuilder(
                        builder: (context, setState) {
                          final controller = FixedExtentScrollController(initialItem: selectedMinutes - 1);
                          return ListWheelScrollView.useDelegate(
                            controller: controller,
                            itemExtent: 40.h,
                            diameterRatio: 1.8,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (value) => setState(() => selectedMinutes = value + 1),
                            childDelegate: ListWheelChildBuilderDelegate(
                              builder: (context, index) {
                                final isSelected = index + 1 == selectedMinutes;
                                return Center(
                                  child: Text(
                                    "${index + 1} min",
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.white54,
                                      fontSize: isSelected ? 18.sp : 14.sp,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                );
                              },
                              childCount: 120,
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            player.cancelSleepTimer();
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent.withOpacity(0.8),
                            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                            elevation: 0,
                          ),
                          child: Text("Cancel", style: TextStyle(color: Colors.white, fontSize: 14.sp)),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            player.startSleepTimer(Duration(minutes: selectedMinutes));
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent.withOpacity(0.85),
                            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                            elevation: 0,
                          ),
                          child: Text("Start", style: TextStyle(color: Colors.white, fontSize: 14.sp)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}




