/// `{"title": "Wikipedia", "url": "https://…", "type": {"key": "/type/link"}}`
class WorkLink {
  const WorkLink({required this.title, required this.url});

  factory WorkLink.fromJson(Map<String, dynamic> json) => WorkLink(
        title: json['title'] as String,
        url: json['url'] as String,
      );

  final String title;
  final String url;

  Map<String, dynamic> toJson() => {'title': title, 'url': url};
}
