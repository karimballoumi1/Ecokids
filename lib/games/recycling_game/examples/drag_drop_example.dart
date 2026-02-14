import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recycling_game_provider.dart';

/// Example of how to implement drag and drop in the recycling game
/// This is a simplified version for reference

class DragDropExample extends StatelessWidget {
  const DragDropExample({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<RecyclingGameProvider>(
      builder: (context, provider, child) {
        return Stack(
          children: [
            // Falling objects that can be dragged
            ...provider.fallingObjects.map((fallingObj) {
              return Positioned(
                left: fallingObj.xPosition * MediaQuery.of(context).size.width,
                top: fallingObj.yPosition * MediaQuery.of(context).size.height,
                child: Draggable<FallingObject>(
                  data: fallingObj,
                  feedback: Material(
                    color: Colors.transparent,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: fallingObj.object.color,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          fallingObj.object.icon,
                          style: const TextStyle(fontSize: 48),
                        ),
                      ),
                    ),
                  ),
                  childWhenDragging: Container(),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: fallingObj.object.color,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        fallingObj.object.icon,
                        style: const TextStyle(fontSize: 48),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
            
            // Recycling bins as drop targets
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Row(
                children: provider.recyclingBins.entries.map((entry) {
                  final bin = entry.value;
                  return Expanded(
                    child: DragTarget<FallingObject>(
                      onAccept: (fallingObject) {
                        provider.sortObject(fallingObject, bin.category);
                      },
                      builder: (context, candidateData, rejectedData) {
                        return Container(
                          height: 100,
                          color: candidateData.isNotEmpty
                              ? bin.color.withOpacity(0.5)
                              : bin.color.withOpacity(0.3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(bin.icon, color: bin.color),
                              Text(bin.name),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}
