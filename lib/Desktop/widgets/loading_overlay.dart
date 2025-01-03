import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';

class LoadingOverlay extends StatelessWidget {
  final bool isLoading;

  const LoadingOverlay({super.key, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? Stack(
            children: [
              Opacity(
                opacity: 0.7,
                child: ModalBarrier(
                  dismissible: false,
                  color: Colors.white,
                ),
              ),
              Center(
                child: SizedBox(
                  width: 50, 
                  height: 50, 
                  child: const LoadingIndicator(
                    indicatorType: Indicator.ballScale, 
                    colors: [Color(0xFF1c49ff), Colors.white],
                    strokeWidth: 2,
                    backgroundColor: Colors.white,
                    pathBackgroundColor: Colors.black,
                  ),
                ),
              ),
            ],
          )
        : const SizedBox.shrink(); 
  }
}
