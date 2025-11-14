// File: lib/features/product/presentation/pages/product_list_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:product_dashboard/core/theme/theme_cubit.dart';
import 'package:product_dashboard/core/utils/secure_storage.dart';
import '../../data/models/product_model.dart';
import '../blocs/product_bloc.dart';
import '../blocs/product_event.dart';
import '../blocs/product_state.dart';
import '../widgets/loading_widget.dart';
import '../widgets/product_form.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});
  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final text = _searchController.text.trim();
      context.read<ProductBloc>().add(FetchProducts(
            skip: 0,
            search: text.isEmpty ? null : text,
            category: _selectedCategory,
          ));
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<ProductBloc>().state;
      if (state is ProductLoaded && !state.hasReachedMax) {
        final search = _searchController.text.trim();
        context.read<ProductBloc>().add(FetchProducts(
              skip: state.products.length,
              search: search.isEmpty ? null : search,
              category: _selectedCategory,
            ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Dashboard'),
        // backgroundColor: Colors.lightBlue,
        centerTitle: true,
      ),
      drawer: !isDesktop ? const Sidebar() : null,
      body: Row(
        children: [
          if (isDesktop)
            Container(
              width: 240,
              color: Theme.of(context).scaffoldBackgroundColor,
              child: const Sidebar(),
            ),
          Expanded(
            child: Column(
              children: [
                _buildSearchFilterBar(),
                Expanded(
                  child: BlocBuilder<ProductBloc, ProductState>(
                    buildWhen: (previous, current) {
                      if (current is ProductLoading) return true;
                      if (previous is ProductLoaded &&
                          current is ProductLoaded) {
                        return previous.products != current.products ||
                            previous.products.length !=
                                current.products.length ||
                            previous.hasReachedMax != current.hasReachedMax;
                      }
                      return true;
                    },
                    builder: (context, state) {
                      if (state is ProductInitial ||
                          (state is ProductLoading && state.isFirstFetch)) {
                        return const LoadingWidget();
                      }

                      if (state is ProductError) {
                        return Center(child: Text('Error: ${state.message}'));
                      }

                      List<ProductModel> products = [];
                      bool hasReachedMax = true;

                      if (state is ProductLoaded) {
                        products = state.products;
                        hasReachedMax = state.hasReachedMax;
                      } else if (state is ProductLoading) {
                        products = state.products;
                        hasReachedMax = false;
                      }

                      if (products.isEmpty && state is ProductLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (products.isEmpty) {
                        return const Center(child: Text('No products found'));
                      }

                      return isDesktop
                          ? _buildScrollableDataTable(products, hasReachedMax)
                          : _buildGridView(products, hasReachedMax);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, child) {
                return TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search products...",
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: value.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              context
                                  .read<ProductBloc>()
                                  .add(const FetchProducts(skip: 0));
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollableDataTable(
      List<ProductModel> products, bool hasReachedMax) {
    return Scrollbar(
      controller: _scrollController,
      thumbVisibility: true,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: _scrollController,
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text("ID")),
                  DataColumn(label: Text("Image")),
                  DataColumn(label: Text("Name")),
                  DataColumn(label: Text("Category")),
                  DataColumn(label: Text("Price")),
                  DataColumn(label: Text("Stock")),
                  DataColumn(label: Text("Actions")),
                ],
                rows: products.map((p) {
                  return DataRow(cells: [
                    DataCell(Text(p.id.toString())),
                    DataCell(SizedBox(
                      width: 50,
                      height: 50,
                      child: Image.network(
                        p.thumbnail,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          print('Thumbnail render error: $error');
                          return const Icon(Icons.error);
                        },
                      ),
                    )),
                    DataCell(Text(p.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                    DataCell(Text(p.category)),
                    DataCell(Text("\$${p.price}")),
                    DataCell(Text(p.stockStatus)),
                    DataCell(Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18),
                          onPressed: () =>
                              _showAddEditDialog(context, product: p),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete,
                              size: 18, color: Colors.red),
                          onPressed: () => context
                              .read<ProductBloc>()
                              .add(DeleteProduct(p.id)),
                        ),
                      ],
                    )),
                  ]);
                }).toList(),
              ),
            ),
            if (hasReachedMax && products.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No more products to load',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGridView(List<ProductModel> products, bool hasReachedMax) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<ProductBloc>().add(const FetchProducts(skip: 0));
      },
      child: GridView.builder(
        key: const PageStorageKey<String>('product_grid'),
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: products.length + (hasReachedMax ? 1 : 1),
        itemBuilder: (context, index) {
          if (index >= products.length) {
            if (hasReachedMax) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: Text(
                    'No more products to load',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              );
            }
            context
                .read<ProductBloc>()
                .add(FetchProducts(skip: products.length));
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return _buildProductCard(products[index]);
        },
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Image.network(
              product.thumbnail,
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                print('Thumbnail render error: $error');
                return const Icon(Icons.error);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text("\$${product.price}",
                    style: const TextStyle(color: Colors.green)),
                Text(product.category, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddEditDialog(BuildContext context, {ProductModel? product}) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        content: SizedBox(width: 500, child: ProductForm(product: product)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Drawer(
      child: Column(
        children: [
          // Header: App Logo/Title
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey,
            // color: theme.cardColor,
            child: const Row(
              children: [
                Icon(Icons.store, color: Colors.white, size: 30),
                SizedBox(width: 10),
                Text(
                  'Product Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Navigation Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.dashboard,color: Colors.grey,),
                  title: const Text('Dashboard',style: TextStyle(color: Colors.grey),),
                  onTap: () {
                    // Already on Products page, so just close drawer on mobile
                    if (MediaQuery.of(context).size.width <= 900) {
                      Navigator.pop(context);
                    }
                  },
                  selected: true,
                  // selectedTileColor: theme.primaryColor.withOpacity(0.1),
                ),
                ListTile(
                  leading: const Icon(Icons.category),
                  title: const Text('Categories'),
                  onTap: () {
                    // Add navigation to Categories page (future feature)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Categories page coming soon!')),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text('Settings'),
                  onTap: () {
                    // Add navigation to Settings page (future feature)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Settings page coming soon!')),
                    );
                  },
                ),
              ],
            ),
          ),
          // User Profile & Actions
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor:Colors.grey,
                  child: const Text('U', style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(width: 10),
                const Expanded(
                    child: Text('User Name',
                        style: TextStyle(fontWeight: FontWeight.w600))),
              ],
            ),
          ),
          ListTile(
            leading: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            title: const Text('Toggle Theme'),
            onTap: () => context.read<ThemeCubit>().toggleTheme(),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout'),
            onTap: () async {
              await SecureStorage.clear();
              context.go('/login');
            },
          ),
        ],
      ),
    );
  }
}
