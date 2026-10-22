class_name GanttGenerator
extends Node

## Generates a Gantt chart timeline array.
## processes: Array of Arrays where each row is [burst_time, arrival_time, priority]
## gantt_size: Total time units for the chart
## algorithm: String ("fcfs", "sjf", "priority")
static func generate_gantt_chart(processes: Array, gantt_size: int, algorithm: String) -> Array:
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
			"completed": false
		})
		
	var active_process_id = -1
	
	# Simulate time step by time step up to the specified gantt size
	for t in range(gantt_size):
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
				match algorithm.to_lower():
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
