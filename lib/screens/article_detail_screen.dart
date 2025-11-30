import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../models/article_model.dart';

class ArticleDetailScreen extends StatelessWidget {
  final Article article;

  const ArticleDetailScreen({Key? key, required this.article}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String formattedDate = '';
    if (article.publishedAt != null) {
      try {
        DateTime parsedDate = DateTime.parse(article.publishedAt!);
        formattedDate = DateFormat('MMM dd, yyyy - HH:mm').format(parsedDate);
      } catch (e) {
        formattedDate = article.publishedAt!;
      }
    }

    String contentText = article.content ?? '';
    contentText = contentText.replaceAll(RegExp(r"\[\+\d+ chars\]"), "");

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.white,
      child: Column(
        children: [
          Container(
            color: const Color(0xFF1F2B5B),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Row(
                        children: [
                          Icon(CupertinoIcons.back, color: Colors.white),
                          Text("Back", style: TextStyle(color: Colors.white)),
                        ],
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      'Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(width: 70),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (article.urlToImage != null)
                    CachedNetworkImage(
                      imageUrl: article.urlToImage!,
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 250,
                        color: CupertinoColors.systemGrey5,
                        child: const Center(child: CupertinoActivityIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 250,
                        color: CupertinoColors.systemGrey5,
                        child: const Icon(CupertinoIcons.exclamationmark_triangle, size: 50),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.title ?? 'No Title',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: CupertinoColors.black,
                            height: 1.2,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue[100],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                article.source?.name ?? 'Unknown',
                                style: TextStyle(
                                  color: Colors.blue[900],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                article.author ?? '',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontStyle: FontStyle.italic,
                                  color: CupertinoColors.systemGrey,
                                  fontSize: 14,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        Text(
                            formattedDate,
                            style: const TextStyle(
                              color: CupertinoColors.systemGrey,
                              fontSize: 14,
                              decoration: TextDecoration.none,
                            )
                        ),
                        const SizedBox(height: 20),
                        const Divider(color: CupertinoColors.separator),
                        const SizedBox(height: 20),

                        if (article.description != null)
                          Text(
                            article.description!,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                              color: CupertinoColors.black,
                              decoration: TextDecoration.none,
                            ),
                          ),

                        const SizedBox(height: 20),

                        if (contentText.isNotEmpty)
                          Text(
                            "$contentText...",
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: Color(0xFF4A4A4A),
                              decoration: TextDecoration.none,
                            ),
                          ),

                        const SizedBox(height: 40),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemGrey6,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                "To read the full story, please visit the source:",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: CupertinoColors.systemGrey,
                                  fontSize: 13,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                              const SizedBox(height: 10),
                              CupertinoButton.filled(
                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                                borderRadius: BorderRadius.circular(30),
                                onPressed: () {
                                  debugPrint("Opening: ${article.url}");
                                  // This part does not re-direct you to the web-site from the app
                                  // directly, as I was to lazy to implement that :), but it prints
                                  // out the link of the appropriate article in the console.
                                },
                                child: const Text(
                                  "Go to website",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}