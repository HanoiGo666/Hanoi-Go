import 'package:flutter/material.dart';

void main() => runApp(const HanoiGoApp());

class HanoiGoApp extends StatelessWidget {
  const HanoiGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hanoi Go',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF16845B), useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int language = 0;
  int tab = 0;

  static const languages = ['Tiếng Việt', '中文', 'English'];
  static const titles = ['Dịch vụ quanh bạn', '身边的生活服务', 'Services near you'];
  static const categories = [
    ['Beauty & Hair', 'Laundry & Cleaning', 'Home Repair', 'Food & Drink', 'Car & Motorbike'],
    ['美容美发', '洗衣家政', '家庭维修', '餐饮美食', '汽车摩托车'],
    ['Beauty & Hair', 'Laundry & Cleaning', 'Home Repair', 'Food & Drink', 'Auto & Motorbike'],
  ];
  static const demo = [
    ['Salon Demo', 'Beauty & Hair', 'From 150,000 VND'],
    ['Laundry Demo', 'Laundry & Cleaning', 'From 30,000 VND'],
    ['Home Repair Demo', 'Home Repair', 'Request a quote'],
  ];

  @override
  Widget build(BuildContext context) {
    final cats = categories[language];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hanoi Go', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<int>(
            initialValue: language,
            onSelected: (v) => setState(() => language = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 0, child: Text('Tiếng Việt')),
              PopupMenuItem(value: 1, child: Text('中文')),
              PopupMenuItem(value: 2, child: Text('English')),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(child: Text(languages[language])),
            ),
          ),
        ],
      ),
      body: tab == 0 ? _home(cats) : _simpleTab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.event_note), label: 'Bookings'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Account'),
        ],
      ),
    );
  }

  Widget _home(List<String> cats) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text(titles[language], style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      TextField(
        decoration: InputDecoration(
          hintText: language == 1 ? '搜索商家或服务' : language == 0 ? 'Tìm cửa hàng hoặc dịch vụ' : 'Search businesses or services',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      const SizedBox(height: 20),
      Text(language == 1 ? '服务分类' : language == 0 ? 'Danh mục dịch vụ' : 'Categories',
          style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        itemCount: cats.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: 2.7, crossAxisSpacing: 10, mainAxisSpacing: 10),
        itemBuilder: (_, i) => Card(
          child: Center(child: Padding(padding: const EdgeInsets.all(8), child: Text(cats[i], textAlign: TextAlign.center))),
        ),
      ),
      const SizedBox(height: 20),
      Text(language == 1 ? '推荐商家（演示数据）' : language == 0 ? 'Cửa hàng gợi ý (dữ liệu mẫu)' : 'Featured businesses (demo data)',
          style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      ...demo.map((b) => Card(
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.storefront)),
          title: Text(b[0]),
          subtitle: Text('${b[1]} · ${b[2]}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showDialog(context: context, builder: (_) => AlertDialog(
            title: Text(b[0]),
            content: const Text('Demo listing only. Connect Supabase and add verified merchant data before public launch.'),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
          )),
        ),
      )),
    ],
  );

  Widget _simpleTab() => Center(
    child: Text(tab == 1
      ? (language == 1 ? '预约记录将在连接数据库后启用' : language == 0 ? 'Lịch đặt sẽ hiển thị sau khi kết nối cơ sở dữ liệu' : 'Bookings will appear after database setup')
      : (language == 1 ? '账户功能将在下一步启用' : language == 0 ? 'Tài khoản sẽ được bật ở bước tiếp theo' : 'Account features will be enabled in the next step')),
  );
}
