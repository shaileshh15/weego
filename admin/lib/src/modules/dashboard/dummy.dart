//
// // lib/pages/root_page.dart
// import 'package:admin/src/navigation/app_router.dart';
// import 'package:auto_route/auto_route.dart';
// import 'package:flutter/material.dart';
//
// @RoutePage()
// class RootPage extends StatelessWidget {
//   const RootPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // Check authentication status here
//     final bool isAuthenticated = true;
//
//     if (isAuthenticated) {
//       return AutoRouter.declarative(
//         routes: (_) => [
//           DashboardRoute(),
//         ],
//       );
//     } else {
//       return AutoRouter.declarative(
//         routes: (_) => [
//           LoginRoute(),
//         ],
//       );
//     }
//   }
// }
//
// @RoutePage()
// class LoginPage extends StatelessWidget {
//   const LoginPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Login')),
//       body: Center(
//         child: ElevatedButton(
//           onPressed: () {
//             context.replaceRoute(const DashboardRoute());
//           },
//           child: const Text('Login'),
//         ),
//       ),
//     );
//   }
// }
//
//
// class NavItem {
//   final String title;
//   final IconData icon;
//   final String routePath;
//
//   const NavItem({
//     required this.title,
//     required this.icon,
//     required this.routePath,
//   });
// }
//
// final List<NavItem> dashboardNavItems = [
//   const NavItem(
//     title: 'Overview',
//     icon: Icons.dashboard,
//     routePath: '/dashboard/overview',
//   ),
//   const NavItem(
//     title: 'Users',
//     icon: Icons.people,
//     routePath: '/dashboard/users',
//   ),
//   const NavItem(
//     title: 'Products',
//     icon: Icons.inventory,
//     routePath: '/dashboard/products',
//   ),
//   const NavItem(
//     title: 'Settings',
//     icon: Icons.settings,
//     routePath: '/dashboard/settings',
//   ),
// ];
//
//
// @RoutePage()
// class DashboardPage extends StatefulWidget {
//   const DashboardPage({super.key});
//
//   @override
//   State<DashboardPage> createState() => _DashboardPageState();
// }
//
// class _DashboardPageState extends State<DashboardPage> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//
//   @override
//   Widget build(BuildContext context) {
//     return AutoTabsRouter(
//       routes: const [
//         OverviewRoute(),
//         UsersWrapperRoute(),
//         ProductsWrapperRoute(),
//         SettingsRoute(),
//       ],
//       builder: (context, child) {
//         final tabsRouter = AutoTabsRouter.of(context);
//         final isLargeScreen = MediaQuery.of(context).size.width >= 1200;
//         final isMediumScreen = MediaQuery.of(context).size.width >= 600 &&
//             MediaQuery.of(context).size.width < 1200;
//
//         return Scaffold(
//           key: _scaffoldKey,
//           appBar: AppBar(
//             title: Text(dashboardNavItems[tabsRouter.activeIndex].title),
//             leading: !isLargeScreen && !isMediumScreen
//                 ? IconButton(
//               icon: const Icon(Icons.menu),
//               onPressed: () {
//                 _scaffoldKey.currentState?.openDrawer();
//               },
//             )
//                 : null,
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.notifications),
//                 onPressed: () {},
//               ),
//               IconButton(
//                 icon: const Icon(Icons.account_circle),
//                 onPressed: () {},
//               ),
//               const SizedBox(width: 8),
//             ],
//           ),
//           drawer: !isLargeScreen && !isMediumScreen
//               ? DashboardDrawer(
//             activeIndex: tabsRouter.activeIndex,
//             onItemSelected: tabsRouter.setActiveIndex,
//           )
//               : null,
//           body: Row(
//             children: [
//               if (isLargeScreen || isMediumScreen)
//                 DashboardNavigationRail(
//                   extended: isLargeScreen,
//                   activeIndex: tabsRouter.activeIndex,
//                   onDestinationSelected: tabsRouter.setActiveIndex,
//                 ),
//               Expanded(
//                 child: Container(
//                   color: Theme.of(context).colorScheme.surface,
//                   child: child,
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
//
//
// class DashboardDrawer extends StatelessWidget {
//   final int activeIndex;
//   final Function(int) onItemSelected;
//
//   const DashboardDrawer({
//     required this.activeIndex,
//     required this.onItemSelected,
//     super.key,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: Column(
//         children: [
//           DrawerHeader(
//             decoration: BoxDecoration(
//               color: Theme.of(context).primaryColor,
//             ),
//             child: const Center(
//               child: Text(
//                 'Admin Dashboard',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 24,
//                 ),
//               ),
//             ),
//           ),
//           Expanded(
//             child: ListView.builder(
//               itemCount: dashboardNavItems.length,
//               itemBuilder: (context, index) {
//                 final item = dashboardNavItems[index];
//                 return ListTile(
//                   leading: Icon(
//                     item.icon,
//                     color: activeIndex == index
//                         ? Theme.of(context).primaryColor
//                         : null,
//                   ),
//                   title: Text(
//                     item.title,
//                     style: TextStyle(
//                       color: activeIndex == index
//                           ? Theme.of(context).primaryColor
//                           : null,
//                     ),
//                   ),
//                   selected: activeIndex == index,
//                   onTap: () {
//                     onItemSelected(index);
//                     Navigator.pop(context);
//                   },
//                 );
//               },
//             ),
//           ),
//           const Divider(),
//           ListTile(
//             leading: const Icon(Icons.logout),
//             title: const Text('Logout'),
//             onTap: () {
//               // Handle logout
//               Navigator.pop(context);
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class DashboardNavigationRail extends StatelessWidget {
//   final bool extended;
//   final int activeIndex;
//   final Function(int) onDestinationSelected;
//
//   const DashboardNavigationRail({
//     required this.extended,
//     required this.activeIndex,
//     required this.onDestinationSelected,
//     super.key,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return NavigationRail(
//       extended: extended,
//       selectedIndex: activeIndex,
//       onDestinationSelected: onDestinationSelected,
//       leading: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         child: Column(
//           children: [
//             extended
//                 ? Text(
//               'Admin Dashboard',
//               style: Theme.of(context).textTheme.titleLarge,
//             )
//                 : const Icon(Icons.account_balance, size: 28),
//             const SizedBox(height: 16),
//           ],
//         ),
//       ),
//       destinations: dashboardNavItems.map((item) {
//         return NavigationRailDestination(
//           icon: Icon(item.icon),
//           label: Text(item.title),
//         );
//       }).toList(),
//       trailing: Expanded(
//         child: Align(
//           alignment: Alignment.bottomCenter,
//           child: Padding(
//             padding: const EdgeInsets.only(bottom: 20),
//             child: IconButton(
//               icon: const Icon(Icons.logout),
//               onPressed: () {
//                 // Handle logout
//               },
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//
// @RoutePage()
// class OverviewPage extends StatelessWidget {
//   const OverviewPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: GridView.count(
//         crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 4 :
//         (MediaQuery.of(context).size.width > 800 ? 3 : 2),
//         crossAxisSpacing: 16,
//         mainAxisSpacing: 16,
//         children: [
//           _buildCard(
//             context,
//             'Total Users',
//             '8,249',
//             Icons.people,
//             Colors.blue,
//           ),
//           _buildCard(
//             context,
//             'Products',
//             '1,342',
//             Icons.inventory,
//             Colors.green,
//           ),
//           _buildCard(
//             context,
//             'Revenue',
//             '\$35,840',
//             Icons.attach_money,
//             Colors.orange,
//           ),
//           _buildCard(
//             context,
//             'Orders',
//             '580',
//             Icons.shopping_cart,
//             Colors.purple,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCard(
//       BuildContext context,
//       String title,
//       String value,
//       IconData icon,
//       Color color,
//       ) {
//     return Card(
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               icon,
//               size: 40,
//               color: color,
//             ),
//             const SizedBox(height: 8),
//             Text(
//               title,
//               style: Theme.of(context).textTheme.titleMedium,
//             ),
//             const SizedBox(height: 8),
//             Text(
//               value,
//               style: Theme.of(context).textTheme.headlineMedium,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
//
// @RoutePage()
// class SettingsPage extends StatelessWidget {
//   const SettingsPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Card(
//         child: ListView(
//           children: [
//             const ListTile(
//               title: Text('Settings'),
//               subtitle: Text('Customize your dashboard experience'),
//             ),
//             const Divider(),
//             SwitchListTile(
//               title: const Text('Dark Mode'),
//               subtitle: const Text('Toggle dark theme on/off'),
//               value: false,
//               onChanged: (bool value) {},
//             ),
//             const Divider(),
//             SwitchListTile(
//               title: const Text('Notifications'),
//               subtitle: const Text('Enable push notifications'),
//               value: true,
//               onChanged: (bool value) {},
//             ),
//             const Divider(),
//             ListTile(
//               title: const Text('Account Settings'),
//               subtitle: const Text('Manage your account details'),
//               trailing: const Icon(Icons.arrow_forward_ios),
//               onTap: () {},
//             ),
//             const Divider(),
//             ListTile(
//               title: const Text('Privacy Policy'),
//               trailing: const Icon(Icons.arrow_forward_ios),
//               onTap: () {},
//             ),
//             const Divider(),
//             ListTile(
//               title: const Text('Terms of Service'),
//               trailing: const Icon(Icons.arrow_forward_ios),
//               onTap: () {},
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// @RoutePage()
// class UsersWrapperPage extends StatelessWidget {
//   const UsersWrapperPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const AutoRouter();
//   }
// }
//
//
// @RoutePage()
// class UsersPage extends StatelessWidget {
//   const UsersPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // Sample user data
//     final users = List.generate(20, (index) => {
//       'id': index.toString(),
//       'name': 'User ${index + 1}',
//       'email': 'user${index + 1}@example.com',
//       'role': index % 3 == 0 ? 'Admin' : 'User',
//     });
//
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Card(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Users',
//                     style: Theme.of(context).textTheme.headlineSmall,
//                   ),
//                   ElevatedButton.icon(
//                     icon: const Icon(Icons.add),
//                     label: const Text('Add User'),
//                     onPressed: () {},
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: users.length,
//                   itemBuilder: (context, index) {
//                     final user = users[index];
//                     return ListTile(
//                       leading: CircleAvatar(
//                         child: Text(user['name']!.substring(0, 1)),
//                       ),
//                       title: Text(user['name']!),
//                       subtitle: Text(user['email']!),
//                       trailing: Chip(
//                         label: Text(user['role']!),
//                         backgroundColor: user['role'] == 'Admin'
//                             ? Colors.blue.withOpacity(0.2)
//                             : Colors.grey.withOpacity(0.2),
//                       ),
//                       onTap: () {
//                         context.pushRoute(UserDetailsRoute(id: user['id']!));
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//
// @RoutePage()
// class UserDetailsPage extends StatelessWidget {
//   final String id;
//
//   const UserDetailsPage({
//     @PathParam('id') required this.id,
//     super.key,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     // In a real app, you would fetch user details based on the ID
//     final userData = {
//       'id': id,
//       'name': 'User $id',
//       'email': 'user$id@example.com',
//       'phone': '+1 234 567 890$id',
//       'role': int.parse(id) % 3 == 0 ? 'Admin' : 'User',
//       'status': 'Active',
//       'joinDate': 'Jan 10, 2023',
//     };
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('User ${userData['name']}'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.edit),
//             onPressed: () {},
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   children: [
//                     CircleAvatar(
//                       radius: 50,
//                       child: Text(
//                         userData['name']!.substring(0, 1),
//                         style: const TextStyle(fontSize: 32),
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       userData['name']!,
//                       style: Theme.of(context).textTheme.headlineSmall,
//                     ),
//                     Text(
//                       userData['role']!,
//                       style: Theme.of(context).textTheme.titleMedium,
//                     ),
//                     const SizedBox(height: 8),
//                     Chip(
//                       label: Text(userData['status']!),
//                       backgroundColor: Colors.green.withOpacity(0.2),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'User Information',
//                       style: Theme.of(context).textTheme.titleLarge,
//                     ),
//                     const Divider(),
//                     _buildInfoRow('Email', userData['email']!),
//                     _buildInfoRow('Phone', userData['phone']!),
//                     _buildInfoRow('Join Date', userData['joinDate']!),
//                     _buildInfoRow('User ID', userData['id']!),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 OutlinedButton.icon(
//                   icon: const Icon(Icons.block),
//                   label: const Text('Suspend User'),
//                   onPressed: () {},
//                 ),
//                 const SizedBox(width: 8),
//                 ElevatedButton.icon(
//                   icon: const Icon(Icons.arrow_back),
//                   label: const Text('Back to Users'),
//                   onPressed: () {
//                     context.popRoute();
//                   },
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(
//               label,
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//           ),
//           Expanded(
//             flex: 5,
//             child: Text(value),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
//
// @RoutePage()
// class ProductsWrapperPage extends StatelessWidget {
//   const ProductsWrapperPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const AutoRouter();
//   }
// }
//
// @RoutePage()
// class ProductsPage extends StatelessWidget {
//   const ProductsPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // Sample product data
//     final products = List.generate(20, (index) => {
//       'id': index.toString(),
//       'name': 'Product ${index + 1}',
//       'price': '\$${(index + 1) * 10}.99',
//       'category': index % 3 == 0
//           ? 'Electronics'
//           : (index % 3 == 1 ? 'Clothing' : 'Home'),
//       'stock': (index * 5 + 10).toString(),
//     });
//
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Card(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Products',
//                     style: Theme.of(context).textTheme.headlineSmall,
//                   ),
//                   ElevatedButton.icon(
//                     icon: const Icon(Icons.add),
//                     label: const Text('Add Product'),
//                     onPressed: () {},
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: products.length,
//                   itemBuilder: (context, index) {
//                     final product = products[index];
//                     return ListTile(
//                       leading: Container(
//                         width: 50,
//                         height: 50,
//                         decoration: BoxDecoration(
//                           color: product['category'] == 'Electronics'
//                               ? Colors.blue.withOpacity(0.2)
//                               : (product['category'] == 'Clothing'
//                               ? Colors.green.withOpacity(0.2)
//                               : Colors.orange.withOpacity(0.2)),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Center(
//                           child: Icon(
//                             product['category'] == 'Electronics'
//                                 ? Icons.devices
//                                 : (product['category'] == 'Clothing'
//                                 ? Icons.shopping_bag
//                                 : Icons.home),
//                             color: product['category'] == 'Electronics'
//                                 ? Colors.blue
//                                 : (product['category'] == 'Clothing'
//                                 ? Colors.green
//                                 : Colors.orange),
//                           ),
//                         ),
//                       ),
//                       title: Text(product['name']!),
//                       subtitle: Text('${product['category']} • Stock: ${product['stock']}'),
//                       trailing: Text(
//                         product['price']!,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       onTap: () {
//                         //context.pushRoute(ProductDetailsRoute(id: product['id']!));
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
