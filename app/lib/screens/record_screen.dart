import 'package:flutter/material.dart';

import '../models/farm_destination.dart';
import '../models/farm_record.dart';
import '../theme/app_theme.dart';

class RecordScreen extends StatelessWidget {
  const RecordScreen({
    super.key,
    required this.destination,
    required this.isWide,
    required this.records,
    required this.searchController,
    required this.onSearch,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
  });

  final FarmDestination destination;
  final bool isWide;
  final List<FarmRecord> records;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onCreate;
  final ValueChanged<FarmRecord> onEdit;
  final ValueChanged<FarmRecord> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(isWide ? 32 : 18, 21, isWide ? 32 : 18, 28),
      children: [
        if (isWide) ...[
          const Text(
            'QUẢN LÝ NÔNG TRẠI',
            style: TextStyle(
              color: muted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  destination.title,
                  style: const TextStyle(
                    color: forest,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text('Thêm ${destination.title.toLowerCase()}'),
                style: FilledButton.styleFrom(
                  backgroundColor: forest,
                  foregroundColor: surfaceLift,
                  side: const BorderSide(color: graphite),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Theo dõi và cập nhật ${destination.title.toLowerCase()} của nông trại.',
            style: const TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 21),
        ] else ...[
          Text(
            'Quản lý ${destination.title.toLowerCase()} và theo dõi tiến độ nông trại.',
            style: const TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 15),
        ],
        TextField(
          controller: searchController,
          onChanged: onSearch,
          decoration: InputDecoration(
            hintText: 'Tìm ${destination.title.toLowerCase()}...',
            hintStyle: const TextStyle(color: muted, fontSize: 11),
            prefixIcon: const Icon(Icons.search_rounded, size: 18),
            filled: true,
            fillColor: surfaceLift,
            contentPadding: const EdgeInsets.symmetric(vertical: 11),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: graphite),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: graphite),
            ),
          ),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Text(
              '${records.length} ${destination.title.toLowerCase()}',
              style: const TextStyle(
                color: ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            const Icon(Icons.filter_list_rounded, color: muted, size: 17),
            const SizedBox(width: 4),
            const Text('Gần đây', style: TextStyle(color: muted, fontSize: 10)),
          ],
        ),
        const SizedBox(height: 9),
        if (records.isEmpty)
          _EmptyRecords(
            title: searchController.text.isEmpty
                ? 'Chưa có dữ liệu'
                : 'Không tìm thấy kết quả',
            onCreate: searchController.text.isEmpty ? onCreate : null,
          )
        else
          for (final record in records)
            _RecordTile(
              record: record,
              isWide: isWide,
              onEdit: () => onEdit(record),
              onDelete: () => onDelete(record),
            ),
        const SizedBox(height: 12),
        if (isWide)
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Prototype · Dữ liệu minh họa',
              style: TextStyle(color: muted, fontSize: 9),
            ),
          ),
      ],
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({
    required this.record,
    required this.isWide,
    required this.onEdit,
    required this.onDelete,
  });

  final FarmRecord record;
  final bool isWide;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final statusTone = record.status.contains('Kết thúc')
        ? muted
        : record.status.contains('Còn')
            ? forest
            : statusGreen;
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: EdgeInsets.all(isWide ? 14 : 12),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
      ),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: graphite,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(record.icon, size: 19, color: record.tone),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  record.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 9),
                ),
                if (!isWide) ...[
                  const SizedBox(height: 6),
                  _StatusPill(label: record.status, color: statusTone),
                ],
              ],
            ),
          ),
          if (isWide) ...[
            const SizedBox(width: 12),
            _StatusPill(label: record.status, color: statusTone),
          ],
          const SizedBox(width: 8),
          Text(
            record.value,
            style: const TextStyle(
              color: forest,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (isWide) ...[
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 15),
              label: const Text('Sửa'),
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                side: const BorderSide(color: graphite),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                textStyle: const TextStyle(fontSize: 10),
              ),
            ),
            const SizedBox(width: 6),
            OutlinedButton.icon(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded, size: 15),
              label: const Text('Xóa'),
              style: OutlinedButton.styleFrom(
                foregroundColor: statusRed,
                side: const BorderSide(color: graphite),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                textStyle: const TextStyle(fontSize: 10),
              ),
            ),
          ] else
            PopupMenuButton<String>(
              tooltip: 'Tùy chọn bản ghi',
              color: surfaceLift,
              onSelected: (action) {
                if (action == 'edit') onEdit();
                if (action == 'delete') onDelete();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Sửa bản ghi'),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Xóa bản ghi'),
                ),
              ],
              icon: const Icon(Icons.more_vert_rounded, color: muted),
            ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 5, color: color),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: muted,
              fontFamily: 'monospace',
              fontSize: 9,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords({required this.title, this.onCreate});

  final String title;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
      decoration: BoxDecoration(
        color: surfaceLift,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: graphite),
      ),
      child: Column(
        children: [
          const Icon(Icons.spa_outlined, size: 28, color: irisGlow),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (onCreate != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const Text('Thêm mục đầu tiên'),
            ),
          ],
        ],
      ),
    );
  }
}

