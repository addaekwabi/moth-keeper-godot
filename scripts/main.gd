extends Node3D

const SPEED := 3.8
const SPRINT_SPEED := 6.2
const CROUCH_SPEED := 2.0
const OX := [0.0, 60.0, 120.0, 180.0, 240.0]

var state := "menu"
var chapter := 0
yaw = 0.0
