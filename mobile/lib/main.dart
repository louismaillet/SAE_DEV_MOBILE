import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sae_dev_mobile/UI/ecran2.dart';
import 'package:sae_dev_mobile/UI/mytheme.dart';
import 'package:sae_dev_mobile/UI/ecran1.dart';
import 'package:sae_dev_mobile/UI/settings.dart';
import 'package:sae_dev_mobile/viewmodel/settingsVewModel.dart';





void main() {
  runApp(const TD2App());
}

class TD2App extends StatelessWidget {
  const TD2App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SettingViewModel(),
      child: Consumer<SettingViewModel>(
        builder: (context, settingViewModel, child){
          return MaterialApp(
          title: 'Flight Apps',
          theme: settingViewModel.isDark ? MyTheme.dark() : MyTheme.light(),
          home: TD2Home()
          );
        }
      )

    );
  }
}

class TD2Home extends StatefulWidget {
  TD2Home({super.key});

  final List<Widget> mesPages = <Widget>[
    ScreenOne(),
    ScreenTwo(),
    EcranSettings(),
  ];

  @override
  State<TD2Home> createState() => _TD2HomeState();
}

class _TD2HomeState extends State<TD2Home> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Flights App', style: Theme.of(context).appBarTheme.titleTextStyle),
      ),
      body: widget.mesPages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
