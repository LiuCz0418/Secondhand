<template>
  <image 
    :src="localSrc" 
    :mode="mode"
    :class="['remote-image', customClass]"
    :style="customStyle"
    @error="handleError"
    @load="handleLoad"
  />
</template>

<script>
export default {
  name: 'RemoteImage',
  props: {
    src: {
      type: String,
      required: true
    },
    mode: {
      type: String,
      default: 'aspectFill'
    },
    // 支持class传递
    customClass: {
      type: String,
      default: ''
    },
    // 支持style传递
    customStyle: {
      type: String,
      default: ''
    }
  },
  data() {
    return {
      localSrc: '/static/images/placeholder.png',
      loading: false
    }
  },
  watch: {
    src: {
      immediate: true,
      handler(newSrc) {
        this.loadImage(newSrc)
      }
    }
  },
  methods: {
    async loadImage(url) {
      if (!url) {
        this.localSrc = '/static/images/placeholder.png'
        return
      }
      
      // 如果是 /static/ 开头的本地资源，直接使用
      if (url.startsWith('/static/')) {
        this.localSrc = url
        return
      }
      
      // 如果是 HTTP/HTTPS 开头的外部链接，直接使用
      if (url.startsWith('http://') || url.startsWith('https://')) {
        this.localSrc = url
        return
      }
      
      // 判断是否为真机环境
      const systemInfo = uni.getSystemInfoSync()
      if (systemInfo.platform === 'devtools') {
        // 开发工具环境，直接拼接服务器地址
        const serverIp = uni.getStorageSync('serverIp')
        const serverPort = uni.getStorageSync('serverPort') || '8080'
        const baseUrl = serverIp ? `http://${serverIp}:${serverPort}` : 'http://localhost:8080'
        this.localSrc = baseUrl + url
        return
      }
      
      // 真机环境，下载到本地临时文件
      try {
        this.loading = true
        const serverIp = uni.getStorageSync('serverIp')
        const serverPort = uni.getStorageSync('serverPort') || '8080'
        const baseUrl = `http://${serverIp}:${serverPort}`
        const downloadUrl = baseUrl + url
        
        uni.downloadFile({
          url: downloadUrl,
          success: (res) => {
            if (res.statusCode === 200) {
              this.localSrc = res.tempFilePath
              console.log('[图片下载成功]', url, '->', res.tempFilePath)
            } else {
              console.error('[图片下载失败]', url, res.statusCode)
              this.localSrc = '/static/images/placeholder.png'
            }
          },
          fail: (err) => {
            console.error('[图片下载异常]', url, err)
            this.localSrc = '/static/images/placeholder.png'
          },
          complete: () => {
            this.loading = false
          }
        })
      } catch (e) {
        console.error('[图片加载错误]', url, e)
        this.localSrc = '/static/images/placeholder.png'
        this.loading = false
      }
    },
    
    handleError(e) {
      console.error('[图片加载失败]', this.src, e)
      this.$emit('error', e)
    },
    
    handleLoad(e) {
      this.$emit('load', e)
    }
  }
}
</script>

<style scoped>
.remote-image {
  display: block;
}
</style>
