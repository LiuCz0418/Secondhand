package com.es.secondhand.controller;

import com.es.secondhand.dto.ApiResponse;
import com.es.secondhand.dto.ProductDTO;
import com.es.secondhand.entity.Product;
import com.es.secondhand.repository.ProductRepository;
import com.es.secondhand.service.ProductService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/admin")
@Tag(name = "管理员审核", description = "商品审核管理")
public class AdminController {

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private ProductService productService;

    // 获取待审核商品列表
    @GetMapping("/products/pending")
    @Operation(summary = "获取待审核商品列表")
    public ApiResponse<Page<ProductDTO.ProductListItem>> getPendingProducts(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        PageRequest pageRequest = PageRequest.of(page, size, Sort.by(Sort.Direction.ASC, "createdAt"));
        Page<ProductDTO.ProductListItem> products = productService.getProducts(null, null, pageRequest);
        // 只返回待审核的
        PageRequest pendingRequest = PageRequest.of(page, size, Sort.by(Sort.Direction.ASC, "createdAt"));
        Page<Product> pendingProducts = productRepository.findByStatus(3, pendingRequest);
        Page<ProductDTO.ProductListItem> result = pendingProducts.map(p -> {
            ProductDTO.ProductListItem item = new ProductDTO.ProductListItem();
            item.setId(p.getId());
            item.setName(p.getName());
            item.setPrice(p.getPrice());
            item.setOriginalPrice(p.getOriginalPrice());
            item.setImageUrl(p.getImageUrl());
            item.setLocation(p.getLocation());
            item.setViewCount(p.getViewCount());
            item.setStatus(p.getStatus());
            item.setRejectReason(p.getRejectReason());
            if (p.getCreatedAt() != null) {
                item.setCreatedAt(p.getCreatedAt().toString());
            }
            if (p.getSeller() != null) {
                ProductDTO.SellerInfo sellerInfo = new ProductDTO.SellerInfo();
                sellerInfo.setId(p.getSeller().getId());
                sellerInfo.setUsername(p.getSeller().getUsername());
                sellerInfo.setNickname(p.getSeller().getNickname());
                item.setSeller(sellerInfo);
            }
            return item;
        });
        return ApiResponse.success(result);
    }

    // 审核通过或拒绝
    @PostMapping("/products/{id}/review")
    @Operation(summary = "审核商品")
    public ApiResponse<Void> reviewProduct(
            @PathVariable Integer id,
            @RequestBody ProductDTO.AdminReviewRequest request) {
        try {
            Product product = productRepository.findById(id)
                    .orElseThrow(() -> new RuntimeException("商品不存在"));

            if (request.getApproved()) {
                product.setStatus(1);
                product.setRejectReason(null);
            } else {
                product.setStatus(4);
                product.setRejectReason(request.getRejectReason());
            }

            productRepository.save(product);
            return ApiResponse.success(request.getApproved() ? "审核通过" : "已拒绝", null);
        } catch (Exception e) {
            return ApiResponse.error(400, e.getMessage());
        }
    }
}