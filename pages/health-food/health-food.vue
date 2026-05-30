<template>
  <view class="page">
    <view class="header">
      <text class="title">健康饮食</text>
      <text class="date">{{ todayLabel }}</text>
    </view>

    <view class="stats-row">
      <view class="card stat-card">
        <text class="stat-label">今日热量</text>
        <text class="stat-value">{{ totalCalories }}</text>
        <text class="stat-unit">kcal</text>
        <view class="progress-wrap">
          <view class="progress-bar calorie-bar" :style="{ width: calorieProgress + '%' }" />
        </view>
        <text class="stat-goal">目标 {{ calorieGoal }} kcal</text>
      </view>

      <view class="card stat-card">
        <text class="stat-label">今日饮水</text>
        <text class="stat-value">{{ waterLiters.toFixed(1) }}</text>
        <text class="stat-unit">L</text>
        <view class="progress-wrap">
          <view class="progress-bar water-bar" :style="{ width: waterProgress + '%' }" />
        </view>
        <text class="stat-goal">目标 {{ waterGoal }} L</text>
      </view>
    </view>

    <view class="card section-card">
      <text class="section-title">添加食物</text>
      <view class="form-row">
        <input
          v-model="foodName"
          class="input"
          type="text"
          placeholder="食物名称"
          placeholder-class="placeholder"
        />
        <input
          v-model="foodCalories"
          class="input input-narrow"
          type="number"
          placeholder="热量"
          placeholder-class="placeholder"
        />
      </view>
      <button class="btn btn-primary" @click="addFood">添加食物</button>
    </view>

    <view class="card section-card">
      <text class="section-title">记录饮水</text>
      <view class="form-row">
        <input
          v-model="waterAmount"
          class="input"
          type="digit"
          placeholder="饮水量（升）"
          placeholder-class="placeholder"
        />
      </view>
      <view class="quick-water">
        <button class="btn btn-chip" @click="addWaterQuick(0.25)">+250ml</button>
        <button class="btn btn-chip" @click="addWaterQuick(0.5)">+500ml</button>
        <button class="btn btn-chip" @click="addWaterQuick(1)">+1L</button>
      </view>
      <button class="btn btn-water" @click="addWater">添加饮水</button>
    </view>

    <view class="card list-card">
      <view class="list-header">
        <text class="section-title">今日饮食</text>
        <text class="list-count">{{ foods.length }} 项</text>
      </view>
      <view v-if="foods.length === 0" class="empty">
        <text class="empty-text">还没有记录，添加第一餐吧</text>
      </view>
      <view v-else class="food-list">
        <view v-for="item in foods" :key="item.id" class="food-item">
          <view class="food-info">
            <text class="food-name">{{ item.name }}</text>
            <text class="food-cal">{{ item.calories }} kcal</text>
          </view>
          <button class="btn-delete" @click="removeFood(item.id)">删除</button>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'

interface FoodItem {
  id: string
  name: string
  calories: number
}

interface DayRecord {
  foods: FoodItem[]
  waterLiters: number
}

const STORAGE_KEY = 'health_food_daily_v1'
const DEFAULT_CALORIE_GOAL = 2000
const DEFAULT_WATER_GOAL = 2

const calorieGoal = ref(DEFAULT_CALORIE_GOAL)
const waterGoal = ref(DEFAULT_WATER_GOAL)
const foods = ref<FoodItem[]>([])
const waterLiters = ref(0)

const foodName = ref('')
const foodCalories = ref('')
const waterAmount = ref('')

const todayKey = computed(() => {
  const d = new Date()
  const y = d.getFullYear()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${y}-${m}-${day}`
})

const todayLabel = computed(() => {
  const d = new Date()
  const weekdays = ['周日', '周一', '周二', '周三', '周四', '周五', '周六']
  return `${d.getMonth() + 1}月${d.getDate()}日 ${weekdays[d.getDay()]}`
})

const totalCalories = computed(() =>
  foods.value.reduce((sum, f) => sum + f.calories, 0)
)

const calorieProgress = computed(() => {
  if (calorieGoal.value <= 0) return 0
  return Math.min(100, Math.round((totalCalories.value / calorieGoal.value) * 100))
})

const waterProgress = computed(() => {
  if (waterGoal.value <= 0) return 0
  return Math.min(100, Math.round((waterLiters.value / waterGoal.value) * 100))
})

function loadAllRecords(): Record<string, DayRecord> {
  try {
    const raw = uni.getStorageSync(STORAGE_KEY)
    if (!raw) return {}
    if (typeof raw === 'string') return JSON.parse(raw) as Record<string, DayRecord>
    return raw as Record<string, DayRecord>
  } catch {
    return {}
  }
}

function saveAllRecords(records: Record<string, DayRecord>) {
  uni.setStorageSync(STORAGE_KEY, JSON.stringify(records))
}

function persist() {
  const records = loadAllRecords()
  records[todayKey.value] = {
    foods: foods.value,
    waterLiters: waterLiters.value,
  }
  saveAllRecords(records)
}

function loadToday() {
  const records = loadAllRecords()
  const day = records[todayKey.value]
  if (day) {
    foods.value = day.foods ?? []
    waterLiters.value = day.waterLiters ?? 0
  } else {
    foods.value = []
    waterLiters.value = 0
  }
}

function addFood() {
  const name = foodName.value.trim()
  const cal = Number(foodCalories.value)
  if (!name) {
    uni.showToast({ title: '请输入食物名称', icon: 'none' })
    return
  }
  if (!Number.isFinite(cal) || cal <= 0) {
    uni.showToast({ title: '请输入有效热量', icon: 'none' })
    return
  }
  foods.value.push({
    id: `${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
    name,
    calories: Math.round(cal),
  })
  foodName.value = ''
  foodCalories.value = ''
  persist()
  uni.showToast({ title: '已添加', icon: 'success' })
}

function removeFood(id: string) {
  foods.value = foods.value.filter((f) => f.id !== id)
  persist()
}

function addWaterQuick(liters: number) {
  waterLiters.value = Math.round((waterLiters.value + liters) * 100) / 100
  persist()
  uni.showToast({ title: `+${liters * 1000}ml`, icon: 'success' })
}

function addWater() {
  const amount = Number(waterAmount.value)
  if (!Number.isFinite(amount) || amount <= 0) {
    uni.showToast({ title: '请输入有效饮水量', icon: 'none' })
    return
  }
  waterLiters.value = Math.round((waterLiters.value + amount) * 100) / 100
  waterAmount.value = ''
  persist()
  uni.showToast({ title: '已记录饮水', icon: 'success' })
}

onMounted(() => {
  loadToday()
})

watch(todayKey, () => {
  loadToday()
})
</script>

<style scoped>
.page {
  min-height: 100vh;
  padding: 32rpx 28rpx 48rpx;
  background: linear-gradient(180deg, #e8f5e9 0%, #f5f7fa 240rpx);
  box-sizing: border-box;
}

.header {
  margin-bottom: 28rpx;
}

.title {
  display: block;
  font-size: 44rpx;
  font-weight: 700;
  color: #1b5e20;
}

.date {
  display: block;
  margin-top: 8rpx;
  font-size: 26rpx;
  color: #558b2f;
}

.stats-row {
  display: flex;
  gap: 20rpx;
  margin-bottom: 24rpx;
}

.card {
  background: #fff;
  border-radius: 20rpx;
  box-shadow: 0 8rpx 24rpx rgba(27, 94, 32, 0.08);
}

.stat-card {
  flex: 1;
  padding: 24rpx 20rpx;
  text-align: center;
}

.stat-label {
  display: block;
  font-size: 24rpx;
  color: #757575;
}

.stat-value {
  display: block;
  margin-top: 8rpx;
  font-size: 48rpx;
  font-weight: 700;
  color: #2e7d32;
  line-height: 1.1;
}

.stat-unit {
  font-size: 22rpx;
  color: #81c784;
}

.progress-wrap {
  height: 12rpx;
  margin: 16rpx 8rpx 10rpx;
  background: #e8f5e9;
  border-radius: 6rpx;
  overflow: hidden;
}

.progress-bar {
  height: 100%;
  border-radius: 6rpx;
  transition: width 0.3s ease;
}

.calorie-bar {
  background: linear-gradient(90deg, #66bb6a, #2e7d32);
}

.water-bar {
  background: linear-gradient(90deg, #4fc3f7, #0288d1);
}

.stat-goal {
  font-size: 22rpx;
  color: #9e9e9e;
}

.section-card,
.list-card {
  padding: 28rpx 24rpx;
  margin-bottom: 24rpx;
}

.section-title {
  display: block;
  font-size: 30rpx;
  font-weight: 600;
  color: #37474f;
  margin-bottom: 20rpx;
}

.form-row {
  display: flex;
  gap: 16rpx;
  margin-bottom: 20rpx;
}

.input {
  flex: 1;
  height: 80rpx;
  padding: 0 24rpx;
  font-size: 28rpx;
  background: #f5f5f5;
  border-radius: 12rpx;
  border: 2rpx solid #e0e0e0;
  box-sizing: border-box;
}

.input-narrow {
  flex: 0 0 180rpx;
}

.placeholder {
  color: #bdbdbd;
}

.quick-water {
  display: flex;
  gap: 12rpx;
  margin-bottom: 20rpx;
}

.btn {
  font-size: 28rpx;
  border-radius: 12rpx;
  border: none;
  line-height: 1.4;
}

.btn::after {
  border: none;
}

.btn-primary {
  background: #43a047;
  color: #fff;
  height: 80rpx;
  line-height: 80rpx;
}

.btn-water {
  background: #039be5;
  color: #fff;
  height: 80rpx;
  line-height: 80rpx;
}

.btn-chip {
  flex: 1;
  height: 64rpx;
  line-height: 64rpx;
  font-size: 24rpx;
  background: #e1f5fe;
  color: #0277bd;
  padding: 0;
}

.list-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16rpx;
}

.list-header .section-title {
  margin-bottom: 0;
}

.list-count {
  font-size: 24rpx;
  color: #9e9e9e;
}

.empty {
  padding: 48rpx 0;
  text-align: center;
}

.empty-text {
  font-size: 26rpx;
  color: #bdbdbd;
}

.food-list {
  display: flex;
  flex-direction: column;
  gap: 16rpx;
}

.food-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 20rpx 16rpx;
  background: #fafafa;
  border-radius: 12rpx;
}

.food-info {
  flex: 1;
  min-width: 0;
}

.food-name {
  display: block;
  font-size: 28rpx;
  color: #424242;
  font-weight: 500;
}

.food-cal {
  display: block;
  margin-top: 6rpx;
  font-size: 24rpx;
  color: #66bb6a;
}

.btn-delete {
  flex-shrink: 0;
  margin-left: 16rpx;
  padding: 0 20rpx;
  height: 56rpx;
  line-height: 56rpx;
  font-size: 24rpx;
  background: #ffebee;
  color: #c62828;
}

.btn-delete::after {
  border: none;
}
</style>
