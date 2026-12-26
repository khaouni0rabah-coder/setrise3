import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_viewers.dart';
import '../../user/screens/user_preview_sheet.dart';

class ViewerListSheet extends StatelessWidget {
  const ViewerListSheet({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.5,
        child: ListView(children: [
          for (final v in mockViewers)
            ListTile(
              onTap: () => showUserPreviewSheet(context,
                  userId: v.id,
                  userName: v.userName,
                  username: '@${v.userName}'),
              leading: CircleAvatar(child: Text(v.avatar)),
              title: Text(v.userName,
                  style: const TextStyle(color: LiveColors.text)),
              trailing: v.isModerator
                  ? const Icon(Icons.shield_outlined, color: Colors.white)
                  : v.isVip
                      ? const Icon(Icons.star_outline, color: Colors.white)
                      : null,
            ),
        ]),
      );
}
