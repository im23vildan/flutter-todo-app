import 'package:flutter/material.dart';
import 'package:todo_project/task.dart';

class TodoItem extends StatefulWidget {
  const TodoItem({
    super.key,
    required this.gorev,
    required this.isChecked,
    required this.onChanged,
  });

  final Gorev gorev;
  final bool isChecked;
  final ValueChanged<bool> onChanged;

  @override
  State<TodoItem> createState() => _TodoItemState();
}

class _TodoItemState extends State<TodoItem> {
  @override
  Widget build(BuildContext context) {
    final Gorev gorev = widget.gorev;
    final String detay = [
      if (gorev.tarih != null) tarihYaz(gorev.tarih!),
      if (gorev.saat != null) gorev.saat!.format(context),
      if (gorev.not.isNotEmpty) gorev.not,
    ].join(" • ");

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Opacity(
        opacity: widget.isChecked ? 0.55 : 1,
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          onTap: () => widget.onChanged(!widget.isChecked),
          leading: Icon(gorev.kategori.ikon, size: 36),
          title: Text(
            gorev.baslik,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              decoration: widget.isChecked ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: detay.isEmpty
              ? null
              : Text(detay, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: Checkbox(
            value: widget.isChecked,
            onChanged: (value) => widget.onChanged(value!),
          ),
        ),
      ),
    );
  }
}