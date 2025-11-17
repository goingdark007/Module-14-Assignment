import 'package:flutter/material.dart';
import '../controller/product_controller.dart';
import '../models/products_model.dart';

class ProductDialog extends StatefulWidget {
  final bool isEdit;
  final Data? existingProduct;
  final ProductController productController;
  final Future<void> Function() fetchProductsData;

  const ProductDialog({
    super.key,
    required this.isEdit,
    this.existingProduct,
    required this.productController,
    required this.fetchProductsData,
  });

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {

  late final TextEditingController productNameController;
  late final TextEditingController productImgController;
  late final TextEditingController productUnitPriceController;
  late final TextEditingController productQtyController;
  late final TextEditingController productTotalPriceController;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing values if editing
    productNameController =
        TextEditingController(text: widget.existingProduct?.productName ?? "");
    productImgController =
        TextEditingController(text: widget.existingProduct?.img ?? "");
    productUnitPriceController = TextEditingController(
        text: widget.existingProduct?.unitPrice.toString() ?? "");
    productQtyController =
        TextEditingController(text: widget.existingProduct?.qty.toString() ?? "");
    productTotalPriceController = TextEditingController(
        text: widget.existingProduct?.totalPrice.toString() ?? "");
  }

  @override
  void dispose() {
    // Dispose controllers to prevent memory leaks
    productNameController.dispose();
    productImgController.dispose();
    productUnitPriceController.dispose();
    productQtyController.dispose();
    productTotalPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEdit ? "Edit Product" : "Add Product"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: productNameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: productImgController,
              decoration: const InputDecoration(labelText: "Product Image Link"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: productUnitPriceController,
              decoration: const InputDecoration(labelText: "Unit Price"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: productQtyController,
              decoration: const InputDecoration(labelText: "Quantity"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: productTotalPriceController,
              decoration: const InputDecoration(labelText: "Total Price"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel")),
                ElevatedButton(
                  onPressed: () async {
                    final product = Data(
                      productName: productNameController.text,
                      img: productImgController.text,
                      qty: int.parse(productQtyController.text),
                      unitPrice: int.parse(productUnitPriceController.text),
                      totalPrice: int.parse(productTotalPriceController.text),
                    );

                    bool success;

                    if (widget.isEdit && widget.existingProduct != null) {
                      success = await widget.productController.updateProduct( widget.existingProduct!.sId ,product);
                    } else {
                      success = await widget.productController.createProduct(product);
                    }

                    if (success) {
                      await widget.fetchProductsData();
                      if(!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.isEdit ? "Product Updated" : "Product Added"),));
                    } else {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(widget.isEdit
                            ? "Product Not Updated $success"
                            : "Product Not Added $success"),
                      ));
                    }
                  },
                  child: Text(widget.isEdit ? "Update" : "Save"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
