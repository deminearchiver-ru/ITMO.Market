import 'package:app/flutter.dart';

class const PrototypeCategory({
  required final String id,
  required final String name,
  required final String slug,
  required final int appsCount,
});

class const PrototypeAppBuild({
  required final String id,
  required final String appId,
  required final String versionName,
  required final int versionCode,
  required final String architecture,
  required final String fileName,
  required final int sizeInBytes,
  required final DateTime createdAt,
});

class const PrototypeAppItem({
  required final String id,
  required final String name,
  required final String developer,
  required final String categoryId,
  required final String packageName,
  required final String shortDescription,
  required final String fullDescription,
  required final int ageRating,
  final bool hasIcon = true,
  required final int screenshotCount,
  required final Color color,
  required final IconData icon,
}) {
  String get ageRatingLabel => "$ageRating+";
}
