// import 'package:flutter/material.dart';

// class InfiniteCarouselWidget extends StatefulWidget {
//   final int itemCount;

//   final bool showSlider;
//   final bool showCounter;

//   final Widget Function(
//     BuildContext context,
//     int index,
//     bool isCenter,
//     double scale,
//     double opacity,
//   ) itemBuilder;

//   final Function(int index)? onChanged;

//   const InfiniteCarouselWidget({
//     super.key,
//     required this.itemCount,
//     required this.itemBuilder,
//     this.onChanged,
//     this.showSlider = false,
//     this.showCounter = false,
//   });

//   @override
//   State<InfiniteCarouselWidget> createState() => _InfiniteCarouselWidgetState();
// }

// class _InfiniteCarouselWidgetState extends State<InfiniteCarouselWidget> {
//   static const int virtualItems = 100000;
//   static const int initialPage = 50000;
//   static const double viewportFraction = 0.36;

//   late final PageController controller;

//   int currentIndex = 0;
//   double sliderValue = 0;

//   @override
//   void initState() {
//     super.initState();

//     controller = PageController(
//       initialPage: initialPage,
//       viewportFraction: viewportFraction,
//     );

//     currentIndex = initialPage % widget.itemCount;
//     sliderValue = currentIndex.toDouble();
//   }

//   @override
//   void dispose() {
//     controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (widget.itemCount == 0) {
//       return const SizedBox.shrink();
//     }

//     return Column(
//       children: [
//         Expanded(
//           child: PageView.builder(
//             controller: controller,
//             itemCount: virtualItems,
//             physics: const BouncingScrollPhysics(),
//             onPageChanged: (page) {
//               final realIndex = page % widget.itemCount;

//               setState(() {
//                 currentIndex = realIndex;
//                 sliderValue = realIndex.toDouble();
//               });

//               widget.onChanged?.call(realIndex);
//             },
//             itemBuilder: (context, index) {
//               final realIndex = index % widget.itemCount;

//               return AnimatedBuilder(
//                 animation: controller,
//                 builder: (context, child) {
//                   double page = initialPage.toDouble();

//                   if (controller.hasClients &&
//                       controller.position.hasContentDimensions) {
//                     page = controller.page ?? page;
//                   }

//                   final diff = (page - index).abs();

//                   final isCenter = diff < 0.5;

//                   final scale = isCenter
//                       ? 1.08
//                       : (1 - (diff * 0.34)).clamp(
//                           0.68,
//                           0.82,
//                         );

//                   final opacity = isCenter ? 1.0 : 0.50;

//                   final translateX = (page - index) * 22;

//                   return Center(
//                     child: Transform.translate(
//                       offset: Offset(
//                         translateX,
//                         0,
//                       ),
//                       child: widget.itemBuilder(
//                         context,
//                         realIndex,
//                         isCenter,
//                         scale,
//                         opacity,
//                       ),
//                     ),
//                   );
//                 },
//               );
//             },
//           ),
//         ),
//         if (widget.showCounter)
//           Padding(
//             padding: const EdgeInsets.only(top: 8),
//             child: Text(
//               "${currentIndex + 1} / ${widget.itemCount}",
//               style: const TextStyle(
//                 color: Colors.grey,
//               ),
//             ),
//           ),
//         if (widget.showSlider)
//           Row(
//             children: [
//               const SizedBox(width: 12),
//               const Text(
//                 "1",
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               Expanded(
//                 child: Slider(
//                   value: sliderValue,
//                   min: 0,
//                   max: (widget.itemCount - 1).toDouble(),
//                   onChanged: (value) {
//                     setState(() {
//                       sliderValue = value;
//                     });
//                   },
//                   onChangeEnd: (value) {
//                     final target = value.round();

//                     final currentPage = controller.page?.round() ?? initialPage;

//                     final currentReal = currentPage % widget.itemCount;

//                     final delta = target - currentReal;

//                     controller.animateToPage(
//                       currentPage + delta,
//                       duration: const Duration(
//                         milliseconds: 350,
//                       ),
//                       curve: Curves.easeOut,
//                     );
//                   },
//                 ),
//               ),
//               Text(
//                 "${widget.itemCount}",
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(width: 12),
//             ],
//           ),
//       ],
//     );
//   }
// }
