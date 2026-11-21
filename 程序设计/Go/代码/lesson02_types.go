package main

import "fmt"

func main() {
	var age int = 18
	var name = "小明"
	city := "北京"

	var zeroInt int
	var zeroStr string
	var zeroBool bool

	fmt.Println(age, name, city)
	fmt.Printf("零值：%d / %q / %t\n", zeroInt, zeroStr, zeroBool)

	var a int = 3
	var b float64 = float64(a)
	var f float64 = 3.9
	var c int = int(f) // 正确：结果是 3，直接截断小数
	// var d float64 = a         // 错误：cannot use a as float64
	// var e int = int(3.9)      // 错误：常量 3.9 无法表示为 int
	fmt.Printf("转换：%v, %v\n", b, c)

	const (
		Sunday = iota
		Monday
		Tuesday
	)
	fmt.Printf("星期：%d %d %d\n", Sunday, Monday, Tuesday)

	fmt.Printf("我叫%s，今年%d岁，身高%.2f米\n", "小明", 18, 1.75)
	fmt.Printf("值=%v，类型=%T\n", 18, 18)
}
