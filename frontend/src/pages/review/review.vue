<template>
  <view class="review-page">
    <!-- 商品信息 -->
    <view class="product-card">
      <image class="product-image" :src="getImageUrl(productImage)" mode="aspectFill" />
      <text class="product-name">{{ productName }}</text>
    </view>

    <!-- 总体评分 -->
    <view class="section-card">
      <text class="section-title">总体评分</text>
      <view class="star-row">
        <text
          v-for="i in 5"
          :key="i"
          class="star"
          :class="{ active: i <= form.rating }"
          @click="form.rating = i"
        >★</text>
        <text class="rating-label">{{ ratingLabel }}</text>
      </view>
    </view>

    <!-- 多维度评分 -->
    <view class="section-card">
      <text class="section-title">详细评分（选填）</text>
      <view class="score-row" v-for="item in scoreItems" :key="item.key">
        <text class="score-label">{{ item.label }}</text>
        <view class="mini-stars">
          <text
            v-for="i in 5"
            :key="i"
            class="mini-star"
            :class="{ active: i <= form[item.key] }"
            @click="form[item.key] = i"
          >★</text>
        </view>
      </view>
    </view>

    <!-- 文字评价 -->
    <view class="section-card">
      <text class="section-title">文字评价</text>
      <textarea
        class="comment-input"
        v-model="form.comment"
        placeholder="说说你对这件商品的感受，帮助买家做出更好的选择..."
        maxlength="500"
        :auto-height="true"
      />
      <text class="char-count">{{ form.comment.length }}/500</text>
    </view>

    <!-- 提交按钮 -->
    <view class="submit-wrap">
      <button class="submit-btn" :disabled="submitting" @click="submitReview">
        {{ submitting ? '提交中...' : '提交评价' }}
      </button>
    </view>
  </view>
</template>

<script>
import { reviewApi } from '../../api/index.js'
import { getImageUrl } from '../../utils/image.js'

export default {
  data() {
    return {
      orderId: null,
      productId: null,
      productName: '',
      productImage: '',
      submitting: false,
      form: {
        rating: 5,
        serviceScore: 5,
        descScore: 5,
        shipScore: 5,
        comment: ''
      },
      scoreItems: [
        { key: 'serviceScore', label: '服务质量' },
        { key: 'descScore',    label: '描述准确' },
        { key: 'shipScore',    label: '发货速度' }
      ]
    }
  },
  computed: {
    ratingLabel() {
      const labels = ['', '非常差', '较差', '一般', '满意', '非常满意']
      return labels[this.form.rating] || ''
    }
  },
  onLoad(options) {
    this.orderId = options.orderId ? parseInt(options.orderId) : null
    this.productId = options.productId ? parseInt(options.productId) : null
    this.productName = decodeURIComponent(options.productName || '')
    this.productImage = decodeURIComponent(options.productImage || '')
  },
  methods: {
    getImageUrl,

    async submitReview() {
      if (!this.form.rating) {
        uni.showToast({ title: '请选择评分', icon: 'none' })
        return
      }
      this.submitting = true
      try {
        await reviewApi.createReview({
          orderId: this.orderId,
          productId: this.productId,
          rating: this.form.rating,
          serviceScore: this.form.serviceScore,
          descScore: this.form.descScore,
          shipScore: this.form.shipScore,
          comment: this.form.comment
        })
        uni.showToast({ title: '评价成功', icon: 'success' })
        setTimeout(() => {
          uni.navigateBack()
        }, 1500)
      } catch (e) {
        uni.showToast({ title: e.message || '评价失败', icon: 'none' })
      } finally {
        this.submitting = false
      }
    }
  }
}
</script>

<style scoped>
.review-page {
  min-height: 100vh;
  background-color: #f5f5f5;
  padding-bottom: 160rpx;
}

/* 商品信息 */
.product-card {
  display: flex;
  align-items: center;
  background: #fff;
  padding: 24rpx 30rpx;
  margin-bottom: 20rpx;
}
.product-image {
  width: 100rpx;
  height: 100rpx;
  border-radius: 12rpx;
  flex-shrink: 0;
}
.product-name {
  margin-left: 20rpx;
  font-size: 28rpx;
  color: #333;
  flex: 1;
}

/* 通用卡片 */
.section-card {
  background: #fff;
  margin: 0 0 20rpx;
  padding: 30rpx;
}
.section-title {
  font-size: 28rpx;
  font-weight: bold;
  color: #333;
  display: block;
  margin-bottom: 20rpx;
}

/* 星星评分 */
.star-row {
  display: flex;
  align-items: center;
  gap: 16rpx;
}
.star {
  font-size: 60rpx;
  color: #e0e0e0;
  line-height: 1;
}
.star.active {
  color: #ffb300;
}
.rating-label {
  font-size: 26rpx;
  color: #ff6b35;
  margin-left: 10rpx;
}

/* 详细评分 */
.score-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12rpx 0;
  border-bottom: 1rpx solid #f0f0f0;
}
.score-row:last-child {
  border-bottom: none;
}
.score-label {
  font-size: 26rpx;
  color: #666;
}
.mini-stars {
  display: flex;
  gap: 8rpx;
}
.mini-star {
  font-size: 40rpx;
  color: #e0e0e0;
}
.mini-star.active {
  color: #ffb300;
}

/* 文字评价 */
.comment-input {
  width: 100%;
  min-height: 200rpx;
  font-size: 26rpx;
  color: #333;
  line-height: 1.6;
}
.char-count {
  font-size: 22rpx;
  color: #bbb;
  text-align: right;
  display: block;
  margin-top: 10rpx;
}

/* 提交按钮 */
.submit-wrap {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  padding: 20rpx 30rpx;
  padding-bottom: calc(20rpx + env(safe-area-inset-bottom));
  background: #fff;
  box-shadow: 0 -2rpx 10rpx rgba(0,0,0,0.05);
}
.submit-btn {
  width: 100%;
  background: #ff6b35;
  color: #fff;
  font-size: 32rpx;
  border-radius: 48rpx;
  padding: 24rpx 0;
  border: none;
}
.submit-btn[disabled] {
  background: #ffb99a;
}
</style>
