class Project {
  final String id;
  final String title;
  final String associatedWith;
  final String description;
  final List<String> tags;
  final String liveUrl;
  final String githubUrl;
  final bool featured;
  final String image;
  final bool lightLogoBg;

  const Project({
    required this.id,
    required this.title,
    this.associatedWith = '',
    required this.description,
    required this.tags,
    required this.liveUrl,
    required this.githubUrl,
    this.featured = false,
    required this.image,
    this.lightLogoBg = false,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      associatedWith: json['associatedWith'] as String? ?? '',
      description: json['description'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      liveUrl: json['liveUrl'] as String? ?? '',
      githubUrl: json['githubUrl'] as String? ?? '',
      featured: json['featured'] as bool? ?? false,
      image: json['image'] as String? ?? '',
      lightLogoBg: json['lightLogoBg'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'associatedWith': associatedWith,
        'description': description,
        'tags': tags,
        'liveUrl': liveUrl,
        'githubUrl': githubUrl,
        'featured': featured,
        'image': image,
        'lightLogoBg': lightLogoBg,
      };

  Project copyWith({
    String? id,
    String? title,
    String? associatedWith,
    String? description,
    List<String>? tags,
    String? liveUrl,
    String? githubUrl,
    bool? featured,
    String? image,
    bool? lightLogoBg,
  }) {
    return Project(
      id: id ?? this.id,
      title: title ?? this.title,
      associatedWith: associatedWith ?? this.associatedWith,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      liveUrl: liveUrl ?? this.liveUrl,
      githubUrl: githubUrl ?? this.githubUrl,
      featured: featured ?? this.featured,
      image: image ?? this.image,
      lightLogoBg: lightLogoBg ?? this.lightLogoBg,
    );
  }
}

class GalleryPhoto {
  final String id;
  final String url;
  final String caption;
  final String category;

  const GalleryPhoto({
    required this.id,
    required this.url,
    required this.caption,
    required this.category,
  });

  factory GalleryPhoto.fromJson(Map<String, dynamic> json) {
    return GalleryPhoto(
      id: json['id'] as String? ?? '',
      url: json['url'] as String? ?? '',
      caption: json['caption'] as String? ?? '',
      category: json['category'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'caption': caption,
        'category': category,
      };

  GalleryPhoto copyWith({
    String? id,
    String? url,
    String? caption,
    String? category,
  }) {
    return GalleryPhoto(
      id: id ?? this.id,
      url: url ?? this.url,
      caption: caption ?? this.caption,
      category: category ?? this.category,
    );
  }
}

class BlogPost {
  final String id;
  final String title;
  final String slug;
  final String excerpt;
  final String content;
  final List<String> tags;
  final String coverImage;
  final String publishedAt;
  final bool published;

  const BlogPost({
    required this.id,
    required this.title,
    required this.slug,
    required this.excerpt,
    required this.content,
    required this.tags,
    required this.coverImage,
    required this.publishedAt,
    this.published = true,
  });

  factory BlogPost.fromJson(Map<String, dynamic> json) {
    return BlogPost(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      excerpt: json['excerpt'] as String? ?? '',
      content: json['content'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      coverImage: json['coverImage'] as String? ?? '',
      publishedAt: json['publishedAt'] as String? ?? '',
      published: json['published'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'slug': slug,
        'excerpt': excerpt,
        'content': content,
        'tags': tags,
        'coverImage': coverImage,
        'publishedAt': publishedAt,
        'published': published,
      };

  BlogPost copyWith({
    String? id,
    String? title,
    String? slug,
    String? excerpt,
    String? content,
    List<String>? tags,
    String? coverImage,
    String? publishedAt,
    bool? published,
  }) {
    return BlogPost(
      id: id ?? this.id,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      excerpt: excerpt ?? this.excerpt,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      coverImage: coverImage ?? this.coverImage,
      publishedAt: publishedAt ?? this.publishedAt,
      published: published ?? this.published,
    );
  }
}

class ContactInquiry {
  final String id;
  final String docPath;
  final String name;
  final String email;
  final String followUpType;
  final String message;
  final String createdAt;

  const ContactInquiry({
    required this.id,
    this.docPath = '',
    required this.name,
    required this.email,
    required this.followUpType,
    required this.message,
    required this.createdAt,
  });

  factory ContactInquiry.fromJson(Map<String, dynamic> json, {String docPath = ''}) {
    return ContactInquiry(
      id: json['id'] as String? ?? '',
      docPath: docPath,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      followUpType: json['followUpType'] as String? ?? 'General Inquiry',
      message: json['message'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'followUpType': followUpType,
        'message': message,
        'createdAt': createdAt,
      };
}
