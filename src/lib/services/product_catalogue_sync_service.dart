import '../data/product_store.dart';
import '../models/product.dart' as customer;
import '../owner/owner_store.dart' as owner;

/// Mirrors owner-managed catalogue data into the customer-facing store.
class ProductCatalogueSyncService {
  ProductCatalogueSyncService({
    required this.ownerStore,
    required this.productStore,
  }) {
    ownerStore.addListener(synchronize);
    synchronize();
  }

  final owner.OwnerStore ownerStore;
  final ProductStore productStore;
  bool _disposed = false;

  /// Can also be called explicitly after a batch of owner catalogue changes.
  void synchronize() {
    if (_disposed) return;

    final ownerProducts = ownerStore.catalogue;
    final ownerIds = <String>{};
    for (final source in ownerProducts) {
      if (!ownerIds.add(source.id)) {
        throw StateError('Duplicate owner product ID: ${source.id}');
      }

      final existing = productStore.byId(source.id);
      final synchronized = customer.Product(
        id: source.id,
        name: source.name,
        price: source.price,
        isAvailable: source.isAvailable && source.stock > 0,
        stock: source.stock,
        category: source.category,
        description: source.description,
        imageBytes: source.image,
        // Owner products currently store picked image bytes, while customer
        // samples may have bundled assets. Keep those assets when no owner
        // image has been supplied for the matching stable ID.
        imageAsset: source.image == null
            ? (source.imageAsset ?? existing?.imageAsset)
            : null,
        imageUrl: source.image == null ? existing?.imageUrl : null,
      );

      if (!_matches(existing, synchronized)) {
        productStore.save(synchronized);
      }
    }

    final deletedIds = productStore.products
        .where((product) => !ownerIds.contains(product.id))
        .map((product) => product.id)
        .toList();
    for (final id in deletedIds) {
      productStore.delete(id);
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    ownerStore.removeListener(synchronize);
  }

  bool _matches(customer.Product? current, customer.Product next) {
    if (current == null ||
        current.name != next.name ||
        current.price != next.price ||
        current.isAvailable != next.isAvailable ||
        current.stock != next.stock ||
        current.category != next.category ||
        current.description != next.description ||
        current.imageAsset != next.imageAsset ||
        current.imageUrl != next.imageUrl) {
      return false;
    }

    final currentBytes = current.imageBytes;
    final nextBytes = next.imageBytes;
    if (identical(currentBytes, nextBytes)) return true;
    if (currentBytes == null ||
        nextBytes == null ||
        currentBytes.length != nextBytes.length) {
      return false;
    }
    for (var index = 0; index < currentBytes.length; index++) {
      if (currentBytes[index] != nextBytes[index]) return false;
    }
    return true;
  }
}
