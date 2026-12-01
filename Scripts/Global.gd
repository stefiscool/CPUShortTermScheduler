extends Node

var currentProcessID = -1
var enemyProcessID = -1
var seconds = 0.0
var maxSeconds = 20.0
var statArray = []
var makeArray = false
var playerName = "player"
var algorithm = "fcfs"
var diffTime = 1.0

#for opponent
var tatArray = []
var wtArray = []
var avgTat = 0.0
var avgWt = 0.0
