import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/news_provider.dart';
import '../models/article_model.dart';
import 'article_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _tempSelectedCategory = 'General';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet(BuildContext context) {
    _tempSelectedCategory = context.read<NewsProvider>().selectedCategory;

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Container(
        height: 400,
        padding: const EdgeInsets.only(top: 6.0),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: CupertinoColors.separator, width: 0.5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Text('Cancel'),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                    const Text('Select Category', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17)),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: () {
                        final provider = context.read<NewsProvider>();
                        provider.updateCategorySelection(_tempSelectedCategory);
                        provider.fetchNews();
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StatefulBuilder(
                  builder: (context, setModalState) {
                    return ListView.builder(
                      itemCount: context.read<NewsProvider>().categories.length,
                      itemBuilder: (context, index) {
                        final category = context.read<NewsProvider>().categories[index];
                        final isSelected = category == _tempSelectedCategory;

                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              _tempSelectedCategory = category;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: const BoxDecoration(
                              border: Border(bottom: BorderSide(color: CupertinoColors.separator, width: 0.5)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  category,
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: isSelected ? CupertinoColors.activeBlue : CupertinoColors.label,
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(CupertinoIcons.checkmark_alt, color: CupertinoColors.activeBlue),
                              ],
                            ),
                          ),
                        );
                      },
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

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Column(
        children: [
          Container(
            color: const Color(0xFF1F2B5B),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Title
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'News',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: CupertinoSearchTextField(
                            controller: _searchController,
                            backgroundColor: Colors.white,
                            placeholder: 'Search',
                            placeholderStyle: const TextStyle(color: CupertinoColors.systemGrey),
                            style: const TextStyle(color: Colors.black),
                            onSubmitted: (query) {
                              context.read<NewsProvider>().searchNews(query);
                            },
                            onSuffixTap: () {
                              _searchController.clear();
                              context.read<NewsProvider>().fetchNews();
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          minSize: 0,
                          onPressed: () => _showFilterSheet(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(CupertinoIcons.slider_horizontal_3, color: Color(0xFF1F2B5B)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: Consumer<NewsProvider>(
              builder: (context, newsProvider, child) {
                return CustomScrollView(
                  slivers: [
                    CupertinoSliverRefreshControl(
                      onRefresh: () => newsProvider.fetchNews(query: _searchController.text),
                    ),
                    if (newsProvider.isLoading)
                      const SliverFillRemaining(
                        child: Center(child: CupertinoActivityIndicator(radius: 15)),
                      )
                    else if (newsProvider.errorMessage != null)
                      SliverFillRemaining(
                        child: Center(child: Text(newsProvider.errorMessage!)),
                      )
                    else if (newsProvider.articles.isEmpty)
                        const SliverFillRemaining(
                          child: Center(
                            child: Text(
                              "No Results Found",
                              style: TextStyle(fontSize: 18, color: CupertinoColors.systemGrey),
                            ),
                          ),
                        )
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                                (context, index) {
                              final Article article = newsProvider.articles[index];
                              return ArticleCard(article: article);
                            },
                            childCount: newsProvider.articles.length,
                          ),
                        ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ArticleCard extends StatelessWidget {
  final Article article;
  const ArticleCard({Key? key, required this.article}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => ArticleDetailScreen(article: article),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: CupertinoColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: SizedBox(
                width: 120,
                height: 120,
                child: article.urlToImage != null
                    ? CachedNetworkImage(
                  imageUrl: article.urlToImage!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: CupertinoColors.systemGrey5),
                  errorWidget: (context, url, error) => const Icon(CupertinoIcons.exclamationmark_triangle),
                )
                    : Container(color: CupertinoColors.systemGrey5, child: const Icon(CupertinoIcons.photo)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      article.source?.name ?? 'News',
                      style: const TextStyle(
                        color: CupertinoColors.systemGrey,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      article.title ?? 'No Title',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: CupertinoColors.black,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}