class_name GanttGenerator
extends Node

## Generates a Gantt chart timeline array.
## processes: Array of Arrays where each row is [burst_time, arrival_time, priority]
## gantt_size: Total time units for the chart
## algorithm: String ("fcfs", "sjf", "priority", "rr")
## time_quantum: Time slice length for Round Robin (default: 3)
static func generate_gantt_chart(processes: Array, gantt_size: int, algorithm: String, time_quantum: int = 3) -> Array:
	var chart = []
	chart.resize(gantt_size)
	chart.fill(-1) # -1 represents idle time (nothing running)
	
	var n = processes.size()
	if n == 0 or gantt_size <= 0:
		return chart
		
	# Initialize internal process state tracking
	var p_list = []
	for i in range(n):
		var p = processes[i]
		p_list.append({
			"id": i,
			"burst": p[0],
			"arrival": p[1],
			"priority": p[2] if p.size() > 2 else 0, # Default priority is 0
			"remaining": p[0],
			"completed": false,
			"enqueued": false
		})
		
	var algo = algorithm.to_lower()
	var active_process_id = -1
	var quantum_used = 0
	var ready_queue = []
	
	# Simulate time step by time step up to the specified gantt size
	for t in range(gantt_size):
		if algo == "rr":
			# 1. If the active process finished on the previous tick, release CPU
			if active_process_id != -1 and p_list[active_process_id]["completed"]:
				active_process_id = -1
				quantum_used = 0
			# 2. If the active process used its full time quantum, re-queue it at the back
			elif active_process_id != -1 and quantum_used >= time_quantum:
				ready_queue.append(active_process_id)
				active_process_id = -1
				quantum_used = 0
				
			# 3. Enqueue newly arrived processes at time t (sorted by arrival, then id)
			var newly_arrived = []
			for p in p_list:
				if not p["completed"] and not p["enqueued"] and p["arrival"] <= t:
					newly_arrived.append(p)
					p["enqueued"] = true
					
			newly_arrived.sort_custom(func(a, b):
				if a["arrival"] != b["arrival"]:
					return a["arrival"] < b["arrival"]
				return a["id"] < b["id"]
			)
			
			for p in newly_arrived:
				ready_queue.append(p["id"])
				
			# 4. Dispatch next process from ready queue if CPU is free
			if active_process_id == -1 and ready_queue.size() > 0:
				active_process_id = ready_queue.pop_front()
				quantum_used = 0
				
			# 5. Execute one time unit
			if active_process_id != -1:
				chart[t] = active_process_id
				p_list[active_process_id]["remaining"] -= 1
				quantum_used += 1
				if p_list[active_process_id]["remaining"] <= 0:
					p_list[active_process_id]["completed"] = true
		else:
			# Check if the currently running process has finished
			if active_process_id != -1 and p_list[active_process_id]["completed"]:
				active_process_id = -1
				
			# If no process is running, select the next available process based on the algorithm
			if active_process_id == -1:
				var candidates = []
				for p in p_list:
					if not p["completed"] and p["arrival"] <= t:
						candidates.append(p)
						
				if candidates.size() > 0:
					match algo:
						"fcfs":
							# First-Come, First-Served: Sort by arrival time, then original index
							candidates.sort_custom(func(a, b):
								if a["arrival"] != b["arrival"]:
									return a["arrival"] < b["arrival"]
								return a["id"] < b["id"]
							)
						"sjf":
							# Shortest Job First (Non-preemptive): Sort by remaining burst time
							candidates.sort_custom(func(a, b):
								if a["remaining"] != b["remaining"]:
									return a["remaining"] < b["remaining"]
								if a["arrival"] != b["arrival"]:
									return a["arrival"] < b["arrival"]
								return a["id"] < b["id"]
							)
						"priority":
							# Priority (Non-preemptive): Lower numerical value = higher priority
							candidates.sort_custom(func(a, b):
								if a["priority"] != b["priority"]:
									return a["priority"] < b["priority"]
								if a["arrival"] != b["arrival"]:
									return a["arrival"] < b["arrival"]
								return a["id"] < b["id"]
							)
						_:
							# Default fallback to FCFS
							candidates.sort_custom(func(a, b):
								if a["arrival"] != b["arrival"]:
									return a["arrival"] < b["arrival"]
								return a["id"] < b["id"]
							)
					
					active_process_id = candidates[0]["id"]
					
			# If a process is active, assign it to the current time slot and decrement remaining time
			if active_process_id != -1:
				chart[t] = active_process_id
				p_list[active_process_id]["remaining"] -= 1
				if p_list[active_process_id]["remaining"] <= 0:
					p_list[active_process_id]["completed"] = true
				
	return chart
	
## Calculates the Turnaround Time (TAT) for each process.
## TAT = Completion Time - Arrival Time
static func calculate_turnaround_time(processes: Array, chart: Array) -> Array:
	var n = processes.size()
	var tat = []
	tat.resize(n)
	
	for i in range(n):
		var completion_time = 0
		# Search backwards through the chart to find the last time unit the process ran
		for t in range(chart.size() - 1, -1, -1):
			if chart[t] == i:
				completion_time = t + 1
				break
		
		var arrival = processes[i][1]
		if completion_time == 0:
			tat[i] = 0
		else:
			tat[i] = completion_time - arrival
			
	return tat

## Calculates the Waiting Time (WT) for each process.
## WT = Turnaround Time - Burst Time
static func calculate_waiting_time(processes: Array, chart: Array) -> Array:
	var n = processes.size()
	var tat = calculate_turnaround_time(processes, chart)
	var wt = []
	wt.resize(n)
	
	for i in range(n):
		var burst = processes[i][0]
		wt[i] = max(0, tat[i] - burst)
		
	return wt

## Calculates the Average Turnaround Time.
static func calculate_average_turnaround_time(processes: Array, chart: Array) -> float:
	var tat = calculate_turnaround_time(processes, chart)
	if tat.size() == 0:
		return 0.0
	
	var total = 0.0
	for val in tat:
		total += val
	return total / tat.size()

## Calculates the Average Waiting Time.
static func calculate_average_waiting_time(processes: Array, chart: Array) -> float:
	var wt = calculate_waiting_time(processes, chart)
	if wt.size() == 0:
		return 0.0
		
	var total = 0.0
	for val in wt:
		total += val
	return total / wt.size()
