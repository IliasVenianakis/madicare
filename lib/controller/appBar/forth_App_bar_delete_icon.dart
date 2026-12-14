import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../theme/themes.dart';

/// Custom AppBar widget with a back icon, title, delete icon, and a logo image
class ForthAppBarWithDeleteIcon extends StatelessWidget
    implements PreferredSizeWidget {

  /// Callback for the left icon tap (usually back or menu)
  final VoidCallback? onTap;

  /// Callback for the delete icon tap
  final VoidCallback onTapDelete;

  /// The icon to display on the left
  final IconData myIcon;

  /// The title or medicine name to display in the center
  final String? medicine;

  const ForthAppBarWithDeleteIcon({
    Key? key,
    this.onTap,
    required this.myIcon,
    this.medicine = '',
    required this.onTapDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Same colours and font as SecondCustomAppBar (e.g. "Edit Medication")
    final isDark = context.watch<ThemeCubit>().state.isDark;
    final foreground = blackWhiteColor(isDark);

    return AppBar(
      elevation: 0,
      toolbarHeight: 65,
      automaticallyImplyLeading: false,
      backgroundColor: lightBlueDarkBlue(isDark),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(onTap: onTap, child: Icon(myIcon, color: foreground)),
          Expanded(
            child: Text(
              medicine ?? '',
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'RobotoSlab',
                color: foreground,
                fontSize: 28,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          InkWell(
            onTap: onTapDelete,
            child: Icon(Icons.delete, color: foreground),
          ),
          const SizedBox(width: 8),
          Image(
            width: MediaQuery.of(context).size.width * 0.15,
            height: MediaQuery.of(context).size.height * 0.15,
            color: foreground,
            image: const AssetImage('assets/images/logo.png'),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(65);
}
