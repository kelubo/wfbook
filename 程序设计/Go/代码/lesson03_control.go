package main

import "fmt"

func main() {
	score := 85
	if score >= 90 {
		fmt.Println("优秀")
	} else if score >= 60 {
		fmt.Println("及格")
	} else {
		fmt.Println("不及格")
	}

	if n := len("hello"); n > 3 {
		fmt.Println("字符串够长：", n)
	}

	for i := 0; i < 3; i++ {
		fmt.Print(i, " ")
	}
	fmt.Println()

	n := 0
	for n < 3 {
		n++
	}
	fmt.Println("while 式计数：", n)

	for {
		fmt.Println("只执行一次就 break")
		break
	}

	nums := []int{10, 20, 30}
	for i, v := range nums {
		fmt.Printf("索引%d 值%d\n", i, v)
	}
	for _, ch := range "你好" {
		fmt.Printf("字符%c\n", ch)
	}

	day := 2
	switch day {
	case 1:
		fmt.Println("周一")
	case 2:
		fmt.Println("周二")
	default:
		fmt.Println("其他")
	}

	switch score {
	case 85:
		fmt.Println("85 分")
		fallthrough
	default:
		fmt.Println("fallthrough 进入 default")
	}

Outer:
	for i := 0; i < 3; i++ {
		for j := 0; j < 3; j++ {
			if i == 1 && j == 1 {
				break Outer
			}
			fmt.Printf("%d%d ", i, j)
		}
	}
	fmt.Println()
}
