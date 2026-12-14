import 'dart:async';


import 'package:flutter/material.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:medicare/view/questionnair/mainScreensQuestionnair/second_screen_Medicine_type.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../controller/models/customCardDecorationQ.dart';
import '../../../controller/models/simpleNavigator.dart';

import '../../../controller/appBar/third_app_bar.dart';
import '../../../controller/headers/questionnairHeader.dart';
import '../../../controller/theme/themes.dart';
import 'package:medicare/bloc/medicines/medicines_bloc.dart';
import 'package:medicare/data/repositories/drug_search_repository.dart';
import 'package:medicare/core/medicine_types.dart';
import 'package:medicare/view/questionnair/mainScreensQuestionnair/third_screen_How_Often.dart';

class FirstScreenQ extends StatelessWidget {

  const FirstScreenQ({Key? key}) : super(key: key);
  static const String id = 'FirstScreenQ';

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeCubit>().state; // Theme provider
    final backGroundColor = backgroundColorOfTheMedicinSearchScreens(
        themeProvider.themeMode == ThemeMode.dark); // Background color

    return Scaffold(
      backgroundColor: backGroundColor,
      resizeToAvoidBottomInset: false,
      appBar: ThirdAppBar(
        colorTheme: themeProvider.themeMode == ThemeMode.dark,
        myIcon: EvaIcons.close, // Close icon
        onTap: () {
          Navigator.pop(context); // Go back
        },
        imageColor:
        logoOfTheSearchScreens(themeProvider.themeMode == ThemeMode.dark),
      ),
      body: Column(
        children: [
          const QuestionnairHeader(
            myImagePath: 'assets/images/medicine.png',
            myText: 'What medicine you would like to add?', // Header text
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 60.0),
              child: MedicineSearchForm(), // Main search form
            ),
          ),
        ],
      ),
    );
  }
}

//======================================================
// Stateful widget for the medicine search form
class MedicineSearchForm extends StatefulWidget {

  const MedicineSearchForm({Key? key}) : super(key: key);

  @override
  _MedicineSearchFormState createState() => _MedicineSearchFormState();
}

class _MedicineSearchFormState extends State<MedicineSearchForm> {
  final TextEditingController _searchController = TextEditingController(); // Controller for search field
  List<DrugSuggestion> _drugs = []; // Suggestions to display
  Timer? _debounce; // waits for a pause in typing before searching
  int _searchId = 0; // ignores answers of older searches

  @override
  void initState() {
    super.initState();
    // Start a fresh medicine with an id that no other medicine uses.
    final form = context.read<MedicineFormCubit>();
    form.reset();
    context.read<MedicinesBloc>().newId().then(form.assignId);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      width: double.infinity,
      decoration: getCustomBoxDecoration(
          Theme.of(context).brightness == Brightness.dark), // Card decoration
      child: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height * 0.4,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Text field for medicine search
              TextField(
                onSubmitted: (value) {
                  navigator(value, context); // Navigate when Enter pressed
                },
                controller: _searchController,
                onChanged: _onSearchTextChanged, // Update filtered list on text change
                decoration: InputDecoration(
                    labelText: 'Search Drug',
                    suffixIcon: GestureDetector(
                      child: const Icon(Icons.search), // Search icon
                      onTap: () {
                        navigator(_searchController.text, context); // Navigate when search tapped
                      },
                    )),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _drugs.length, // Number of suggestions
                  itemBuilder: (context, index) {
                    final drug = _drugs[index];
                    return GestureDetector(
                      onTap: () => _select(drug),
                      child: Container(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey.shade600
                            : Colors.grey.shade200, // Background color of each row
                        child: ListTile(
                          textColor: Theme.of(context).brightness ==
                                  Brightness.dark
                              ? Colors.white
                              : Colors.black,
                          title: Text(drug.name),
                          subtitle: drug.details.isEmpty
                              ? null
                              : Text(drug.details,
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Typed name: the user picks the type on the next screen
  void navigator(String value, BuildContext context) {
    if (value.trim().isEmpty) return;
    context.read<MedicineFormCubit>().setName(value.trim()); // Set medicine name
    navigateToScreen(
        context, (context) => const SecondScreenQ()); // Go to next questionnaire screen
  }

  // Drug chosen from the list: fill in what the drug database knows
  // (strength and type) and skip the type screen when the type is known.
  Future<void> _select(DrugSuggestion drug) async {
    FocusScope.of(context).unfocus();
    String strength = '';
    if (drug.strengths.length == 1) {
      strength = drug.strengths.first;
    } else if (drug.strengths.length > 1) {
      final picked = await _pickStrength(drug);
      if (picked == null || !mounted) return; // sheet dismissed
      strength = picked;
    }
    if (!mounted) return;

    final name = strength.isEmpty ? drug.name : '${drug.name} $strength';
    final type = MedicineType.fromRxTerms(drug.route, strength);
    final form = context.read<MedicineFormCubit>()..setName(name);
    setState(() {
      _searchController.text = name;
      _drugs = [];
    });

    if (type == null) {
      navigateToScreen(context, (context) => const SecondScreenQ());
    } else {
      form.setType(type.name, type.imagePath);
      navigateToScreen(context, (context) => ThirdScreenQ());
    }
  }

  // Bottom sheet with the strengths of [drug]. An empty string means
  // "no strength in the name"; null means the sheet was dismissed.
  Future<String?> _pickStrength(DrugSuggestion drug) {
    final isDark = context.read<ThemeCubit>().state.themeMode == ThemeMode.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor:
          isDark ? const Color.fromRGBO(29, 29, 29, 1) : Colors.white,
      builder: (sheetContext) => SafeArea(
        child: ListTileTheme(
          textColor: textColor,
          iconColor: textColor,
          child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.6),
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(drug.name,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    style: TextStyle(color: textColor.withOpacity(0.7)),
                    drug.route.isEmpty
                    ? 'Choose the strength'
                    : '${drug.route} · choose the strength'),
              ),
              Divider(height: 1, color: textColor.withOpacity(0.3)),
              for (final s in drug.strengths)
                ListTile(
                  leading: Image.asset(
                    (MedicineType.fromRxTerms(drug.route, s) ??
                            MedicineType.other)
                        .imagePath,
                    width: 32,
                    height: 32,
                  ),
                  title: Text(s),
                  onTap: () => Navigator.pop(sheetContext, s),
                ),
              ListTile(
                leading: const Icon(Icons.more_horiz),
                title: const Text('Not sure / other'),
                onTap: () => Navigator.pop(sheetContext, ''),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose(); // Dispose controller to avoid memory leaks
    super.dispose();
  }

  // Search 300 ms after the user stops typing
  void _onSearchTextChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      if (!mounted) return;
      final id = ++_searchId;
      final drugs = await context.read<DrugSearchRepository>().search(value);
      if (!mounted || id != _searchId) return;
      setState(() => _drugs = drugs);
    });
  }
}
