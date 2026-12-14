import 'package:flutter/material.dart';
import '../../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../controller/models/customCardDecorationQ.dart';
import '../../../../controller/appBar/third_app_bar.dart';
import '../../../../controller/buttons/bigMainButtons/bigMainButton.dart';
import '../../../../controller/headers/questionnairHeader.dart';
import '../../../../controller/theme/themes.dart';

//Purpose: Simplifies adding a big button with a consistent padding in numeric input screens.
class AdjustmentButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String buttonText;

  const AdjustmentButton({super.key, required this.onPressed, required this.buttonText});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 175.0), // Fixed top padding
      child: CustomElevatedButton(
        buttonText: buttonText,
        onPressed: onPressed,
      ),
    );
  }
}

//?________________________________________________________________________________________________________________________________________________________________________________________________
//Purpose: Provides a styled, consistent instruction box at the top of your numeric input screens.
class CommonDoseDescriptionContainer extends StatelessWidget {
  final String myString;
  const CommonDoseDescriptionContainer({super.key, required this.myString});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.1,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        color: cardTextColorBackground(
            Theme.of(context).brightness == Brightness.dark),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 36, right: 36, top: 24),
        child: Text(
          myString,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
//Purpose: Standard numeric input field used in multiple screens to ensure consistency.
class TextFieldForIntegerQuantity extends StatelessWidget {
  const TextFieldForIntegerQuantity({
    super.key,
    required TextEditingController textEditingController,
    required double myWidth,
    required double myHeight,
  })  : _textEditingController = textEditingController,
        _myWidth = myWidth,
        _myHeight = myHeight;

  final TextEditingController _textEditingController;
  final double _myWidth;
  final double _myHeight;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _myWidth, // Replace 200 with your desired width
      height: _myHeight,
      child: TextField(
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        controller: _textEditingController,

        maxLength: 3,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          hintStyle: TextStyle(),
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            borderSide: BorderSide(width: 36),
          ),
          counterText: '',
        ),
        onChanged:
            (newValue) {},
      ),
    );
  }
}

//?________________________________________________________________________________________________________________________________________________________________________________________________
// Purpose:
//
// Centralizes numeric input UI layout.
// Allows any numeric input screen to reuse the same header, text field, and button layout.
// Supports optional details and description containers for flexibility.

class NumericInputScreenBases extends StatelessWidget {
  final Widget? details;
  final String myTextOfTheButton;
  final bool myFactionalityOfButton;
  final VoidCallback myOnPress;
  final TextEditingController textEditingController;
  final QuestionnairHeader myQuestionnairHeader;
  final CommonDoseDescriptionContainer? myHeaderSpace;
  final double myPadding;

  const NumericInputScreenBases({
    Key? key,
    required this.details,
    required this.myTextOfTheButton,
    required this.myFactionalityOfButton,
    required this.myOnPress,
    required this.textEditingController,
    required this.myQuestionnairHeader,
    required this.myHeaderSpace,
    required this.myPadding,
  }) : super(key: key);

  static const String id = 'NumericInputScreenBases';

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state;
    final backGroundColor = backgroundColorOfTheMedicinSearchScreens(
        themeProvider.themeMode == ThemeMode.dark);
    return Scaffold(
      backgroundColor: backGroundColor,
      resizeToAvoidBottomInset: false,
      appBar: ThirdAppBar(
        colorTheme: themeProvider.themeMode == ThemeMode.dark,
        medicine: context.read<MedicineFormCubit>().state.name,
        myIcon: Icons.arrow_back,
        onTap: () {
          Navigator.pop(context);
        },
        imageColor:
            logoOfTheSearchScreens(themeProvider.themeMode == ThemeMode.dark),
      ),
      body: Column(
        children: [
          myQuestionnairHeader,
          Expanded(
            child: Padding(
              padding:
                  EdgeInsets.only(top: MediaQuery.of(context).size.width * 0.2),
              child: Container(
                height: double.infinity,
                width: double.infinity,
                decoration: getCustomBoxDecoration(
                    Theme.of(context).brightness == Brightness.dark),
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      myHeaderSpace ?? Container(),
                      SizedBox(
                        height: MediaQuery.of(context).size.width * 0.2,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextFieldForIntegerQuantity(
                            myHeight: 40,
                            myWidth: 100,
                            textEditingController: textEditingController,
                          ),
                          const Padding(
                            padding: EdgeInsets.only(top: 10),
                          ),
                          details ?? Container(),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: myPadding),
                        child: CustomElevatedButton(
                          onPressed: myOnPress,
                          buttonText: myTextOfTheButton,
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
