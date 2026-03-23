<template>
  <view class="publish-page">
    <!-- 图片上传区域 -->
    <view class="image-section card">
      <text class="section-title">商品图片（最多9张）</text>
      <view class="image-list">
        <view class="image-item" v-for="(img, index) in images" :key="index">
          <image class="uploaded-image" :src="img" mode="aspectFill" />
          <view class="delete-btn" @click="deleteImage(index)">×</view>
        </view>
        <view class="add-image" @click="chooseImage" v-if="images.length < 9">
          <text class="add-icon">+</text>
          <text class="add-text">添加图片</text>
        </view>
      </view>
    </view>
    
    <!-- 商品信息表单 -->
    <view class="form-section card">
      <view class="form-item">
        <text class="form-label">商品名称</text>
        <input class="form-input" v-model="form.name" placeholder="请输入商品名称" maxlength="100" />
      </view>
      
      <view class="form-item">
        <text class="form-label">商品分类</text>
        <picker :range="categoryNames" @change="onCategoryChange">
          <view class="picker-content">
            <text :class="{ placeholder: !form.categoryId }">
              {{ selectedCategoryName || '请选择分类' }}
            </text>
            <text class="picker-arrow">›</text>
          </view>
        </picker>
      </view>
      
      <view class="form-item">
        <text class="form-label">商品价格</text>
        <view class="price-input-wrapper">
          <text class="price-prefix">¥</text>
          <input class="form-input price-input" v-model="form.price" type="digit" placeholder="0.00" />
        </view>
      </view>
      
      <view class="form-item">
        <text class="form-label">原价（选填）</text>
        <view class="price-input-wrapper">
          <text class="price-prefix">¥</text>
          <input class="form-input price-input" v-model="form.originalPrice" type="digit" placeholder="0.00" />
        </view>
      </view>
      
      <view class="form-item">
        <text class="form-label">商品成色</text>
        <picker :range="conditionOptions" range-key="label" @change="onConditionChange">
          <view class="picker-content">
            <text>{{ selectedConditionLabel || '请选择成色' }}</text>
            <text class="picker-arrow">›</text>
          </view>
        </picker>
      </view>
      
      <view class="form-item">
        <text class="form-label">所在地区</text>
        <input class="form-input" v-model="form.location" placeholder="请输入所在地区" />
      </view>
      
      <view class="form-item textarea-item">
        <text class="form-label">商品描述</text>
        <textarea class="form-textarea" v-model="form.description" placeholder="请详细描述商品的品牌、型号、使用情况等信息..." maxlength="1000" />
        <text class="char-count">{{ form.description?.length || 0 }}/1000</text>
      </view>
    </view>
    
    <!-- 发布按钮 -->
    <view class="publish-btn-wrapper">
      <button class="publish-btn" :disabled="publishing" @click="publishProduct">
        {{ publishing ? '发布中...' : '立即发布' }}
      </button>
    </view>
  </view>
</template>

<script>
import { productApi, uploadImage } from '../../api/index.js'

export default {
  data() {
    return {
      images: [],
      imageUrls: [],
      categories: [],
      form: {
        name: '',
        categoryId: null,
        price: '',
        originalPrice: '',
        conditionLevel: 9,
        location: '',
        description: ''
      },
      conditionOptions: [
        { value: 10, label: '全新' },
        { value: 9, label: '几乎全新' },
        { value: 8, label: '轻微使用痕迹' },
        { value: 7, label: '有使用痕迹' },
        { value: 5, label: '明显使用痕迹' }
      ],
      publishing: false
    }
  },
  computed: {
    categoryNames() {
      return this.categories.map(c => c.name)
    },
    selectedCategoryName() {
      const category = this.categories.find(c => c.id === this.form.categoryId)
      return category?.name
    },
    selectedConditionLabel() {
      const option = this.conditionOptions.find(o => o.value === this.form.conditionLevel)
      return option?.label
    }
  },
  onLoad() {
    this.checkLogin()
    this.loadCategories()
  },
  methods: {
    checkLogin() {
      const token = uni.getStorageSync('token')
      if (!token) {
        uni.showToast({
          title: '请先登录',
          icon: 'none'
        })
        setTimeout(() => {
          uni.navigateTo({
            url: '/pages/login/login'
          })
        }, 1500)
      }
    },
    
    async loadCategories() {
      try {
        const res = await productApi.getCategories()
        this.categories = res.data || []
      } catch (e) {
        console.error('加载分类失败', e)
      }
    },
    
    chooseImage() {
      uni.chooseImage({
        count: 9 - this.images.length,
        sizeType: ['compressed'],
        sourceType: ['album', 'camera'],
        success: (res) => {
          res.tempFilePaths.forEach(path => {
            this.uploadSingleImage(path)
          })
        }
      })
    },
    
    async uploadSingleImage(filePath) {
      uni.showLoading({ title: '上传中...' })
      try {
        const url = await uploadImage(filePath)
        this.images.push(filePath)
        this.imageUrls.push(url)
      } catch (e) {
        uni.showToast({
          title: '图片上传失败',
          icon: 'none'
        })
      } finally {
        uni.hideLoading()
      }
    },
    
    deleteImage(index) {
      this.images.splice(index, 1)
      this.imageUrls.splice(index, 1)
    },
    
    onCategoryChange(e) {
      const index = e.detail.value
      this.form.categoryId = this.categories[index]?.id
    },
    
    onConditionChange(e) {
      const index = e.detail.value
      this.form.conditionLevel = this.conditionOptions[index]?.value
    },
    
    validateForm() {
      if (this.imageUrls.length === 0) {
        uni.showToast({ title: '请上传商品图片', icon: 'none' })
        return false
      }
      if (!this.form.name?.trim()) {
        uni.showToast({ title: '请输入商品名称', icon: 'none' })
        return false
      }
      if (!this.form.price || parseFloat(this.form.price) <= 0) {
        uni.showToast({ title: '请输入有效价格', icon: 'none' })
        return false
      }
      return true
    },
    
    async publishProduct() {
      if (!this.validateForm()) return
      
      this.publishing = true
      try {
        const data = {
          name: this.form.name.trim(),
          description: this.form.description,
          price: parseFloat(this.form.price),
          originalPrice: this.form.originalPrice ? parseFloat(this.form.originalPrice) : null,
          categoryId: this.form.categoryId,
          conditionLevel: this.form.conditionLevel,
          location: this.form.location,
          images: this.imageUrls
        }
        
        await productApi.createProduct(data)
        
        uni.showToast({
          title: '提交成功，等待审核',
          icon: 'none'
        })
        
        setTimeout(() => {
          uni.switchTab({
            url: '/pages/index/index'
          })
        }, 1500)
      } catch (e) {
        console.error('发布失败', e)
      } finally {
        this.publishing = false
      }
    }
  }
}
</script>

<style scoped>
.publish-page {
  min-height: 100vh;
  background-color: #f5f5f5;
  padding-bottom: 150rpx;
}

.card {
  background-color: #ffffff;
  margin: 20rpx;
  padding: 24rpx;
  border-radius: 16rpx;
}

.section-title {
  font-size: 28rpx;
  color: #333333;
  font-weight: bold;
  margin-bottom: 20rpx;
  display: block;
}

/* 图片上传区域 */
.image-list {
  display: flex;
  flex-wrap: wrap;
  gap: 16rpx;
}

.image-item {
  position: relative;
  width: 200rpx;
  height: 200rpx;
}

.uploaded-image {
  width: 100%;
  height: 100%;
  border-radius: 12rpx;
}

.delete-btn {
  position: absolute;
  top: -10rpx;
  right: -10rpx;
  width: 40rpx;
  height: 40rpx;
  background-color: #ff4d4f;
  color: #ffffff;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 28rpx;
}

.add-image {
  width: 200rpx;
  height: 200rpx;
  border: 2rpx dashed #cccccc;
  border-radius: 12rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
}

.add-icon {
  font-size: 60rpx;
  color: #cccccc;
}

.add-text {
  font-size: 24rpx;
  color: #999999;
  margin-top: 8rpx;
}

/* 表单 */
.form-item {
  display: flex;
  align-items: center;
  padding: 24rpx 0;
  border-bottom: 1rpx solid #f0f0f0;
}

.form-item:last-child {
  border-bottom: none;
}

.textarea-item {
  flex-direction: column;
  align-items: flex-start;
}

.form-label {
  font-size: 28rpx;
  color: #333333;
  width: 180rpx;
  flex-shrink: 0;
}

.form-input {
  flex: 1;
  font-size: 28rpx;
  text-align: right;
}

.price-input-wrapper {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: flex-end;
}

.price-prefix {
  font-size: 28rpx;
  color: #ff6b35;
  margin-right: 8rpx;
}

.price-input {
  width: 200rpx;
}

.picker-content {
  flex: 1;
  display: flex;
  justify-content: flex-end;
  align-items: center;
}

.picker-content text {
  font-size: 28rpx;
  color: #333333;
}

.picker-content .placeholder {
  color: #999999;
}

.picker-arrow {
  font-size: 32rpx;
  color: #cccccc;
  margin-left: 10rpx;
}

.form-textarea {
  width: 100%;
  height: 200rpx;
  font-size: 28rpx;
  margin-top: 16rpx;
  padding: 16rpx;
  background-color: #f5f5f5;
  border-radius: 12rpx;
}

.char-count {
  font-size: 24rpx;
  color: #999999;
  text-align: right;
  width: 100%;
  margin-top: 8rpx;
}

/* 发布按钮 */
.publish-btn-wrapper {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  padding: 20rpx;
  background-color: #ffffff;
  box-shadow: 0 -2rpx 10rpx rgba(0, 0, 0, 0.05);
  padding-bottom: calc(20rpx + env(safe-area-inset-bottom));
}

.publish-btn {
  width: 100%;
  height: 88rpx;
  background-color: #ff6b35;
  color: #ffffff;
  border: none;
  border-radius: 44rpx;
  font-size: 32rpx;
}

.publish-btn[disabled] {
  background-color: #ffb399;
}
</style>
