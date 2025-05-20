import 'package:flutter/material.dart';

class SimpleEditableTitle extends StatefulWidget {
  final String title;
  final ValueChanged<String> onChanged;
  final TextStyle? style;

  const SimpleEditableTitle({
    Key? key,
    required this.title,
    required this.onChanged,
    this.style,
  }) : super(key: key);

  @override
  State<SimpleEditableTitle> createState() => _SimpleEditableTitleState();
}

class _SimpleEditableTitleState extends State<SimpleEditableTitle> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.title);
    _focusNode = FocusNode();

    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        final trimmed = _controller.text.trim();
        if (trimmed.isNotEmpty && trimmed != widget.title) {
          widget.onChanged(trimmed);
        } else {
          _controller.text = widget.title;
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        maxLines: null, // <-- wieloliniowe
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.done, // <-- zachowaj OK
        style: widget.style ??
            const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.zero,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: '',
        ),
        cursorColor: Colors.white,
        // na Androidzie naciśnięcie „OK” ukrywa klawiaturę i traci fokus
        // dzięki temu triggeruje się nasz listener w focusNode
      ),
    );
  }
}

// import 'package:flutter/material.dart';
//
// class SimpleEditableTitle extends StatelessWidget {
//   final String title;
//   final ValueChanged<String> onChanged;
//   final TextEditingController _controller;
//   final TextStyle? style;
//
//   SimpleEditableTitle({
//     Key? key,
//     required this.title,
//     required this.onChanged,
//     this.style,
//   })  : _controller = TextEditingController(text: title),
//         super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: double.infinity,
//       child: TextField(
//         // maxLines: null,
//         // keyboardType: TextInputType.multiline,
//         controller: _controller,
//         style: style ??
//             const TextStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//         decoration: const InputDecoration(
//           isDense: true,
//           contentPadding: EdgeInsets.zero,
//           border: InputBorder.none,
//           enabledBorder: InputBorder.none,
//           focusedBorder: InputBorder.none,
//           hintText: '',
//
//         ),
//         cursorColor: Colors.white,
//         onSubmitted: (val) {
//           final trimmed = val.trim();
//           if (trimmed.isNotEmpty && trimmed != title) {
//             onChanged(trimmed);
//           } else {
//             _controller.text = title;
//           }
//         },
//       ),
//     );
//   }
// }
