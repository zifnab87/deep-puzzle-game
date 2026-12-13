extends Node3D
const Book = preload("res://numbers.gd")
const GREEN := Color("58dab5")
const AMBER := Color("ffcd74")
const BLUE := Color("83bafa")
const EXTRA := Color("f97d64")
var number := 1
var kind := "groups"
var cols := 2
var equation := ""
var summary := ""
var whole := false
var previous := []
var dots := []
var goals := []
var paint := []
var sizes := []
var age := 0.0
var angle := 0.0
var tilt := 0.0
var spin := 0.0
var incline := 0.0
var beads:MultiMeshInstance3D
var cam:Camera3D
var holder:Node3D
var ruler := 1.0
var room_fov := 63.0

func setup(camera: Camera3D):
	cam = camera
	holder = %Turntable
	beads = %Beads
	beads.multimesh.instance_count = Book.LIMIT
	beads.multimesh.visible_instance_count = 0
	visible = false

func inspect(n:int):
	if not visible:
		room_fov = cam.fov
	cam.fov = 63.0
	number = n
	visible = true
	cam.cull_mask = 2
	cols = mini(n,maxi(2,floori(sqrt(n))))
	for d in range(cols,1,-1):
		if n%d==0:
			cols = d
			break
	dots.clear()
	for j in n:
		dots.append(Vector3(cos(j*2.4),sin(j*2.4),0)*minf(0.051,1.26/sqrt(n))*sqrt(j))
	beads.multimesh.visible_instance_count = n
	ruler = minf(0.03,0.68/sqrt(n))
	var first := "square" if Book.root(n)>0 else ("triangle" if Book.triangle(n)>0 else "groups")
	arrange(first)
	tick(0)

func leave():
	cam.fov = room_fov
	visible = false
	cam.cull_mask = 1

func spread(direction:int):
	cols = clampi(cols+direction,1,number)
	arrange("groups")

func arrange(which:String):
	kind = which
	previous = dots.duplicate()
	age = 0
	goals.clear()
	paint.clear()
	var width := 1
	var height := 1
	var depth := 1
	var n := number
	var count := 0
	var dim := 1
	spin = 0
	incline = -0.035
	match kind:
		"groups":
			width = cols
			height = ceili(n/float(width))
			count = (n/cols)*cols
			equation = "%d = %d × %d"%[n,n/cols,cols]+(" + %d"%(n-count) if count<n else "")
			summary = "%d left over. Try a different width."%(n-count) if count<n else "Every row is full. %d divides %d."%[cols,n]
			if Book.prime(n): summary = "Prime. Only one column or %d columns makes complete rows."%n
			if n==1: summary = "One has a single positive divisor. Primes have exactly two."
		"square":
			dim = floori(sqrt(n))
			count = dim*dim
			width = dim+int(count<n)
			height = width
			equation = "%d = %d × %d"%[n,dim,dim]+(" + %d"%(n-count) if count<n else "")
			summary = "A perfect square. Its width and height are both %d."%dim if n==count else "Coral beads start the outer edge of the next square."
		"triangle":
			dim = floori((sqrt(8*n+1)-1)/2)
			count = dim*(dim+1)/2
			height = dim+int(count<n)
			width = height
			equation = "%d = %d × %d ÷ 2"%[n,dim,dim+1]+(" + %d"%(n-count) if count<n else "")
			summary = "Each row gains one bead. Two triangles form a %d × %d rectangle."%[dim,dim+1] if n==count else "The bottom row needs %d more to finish the triangle."%(count+dim+1-n)
		"cube":
			dim = 1
			while (dim+1)*(dim+1)*(dim+1)<=n: dim += 1
			count = dim*dim*dim
			width = dim+int(count<n)
			height = width
			depth = width
			spin = -0.55
			incline = 0.45
			equation = "%d = %d × %d × %d"%[n,dim,dim,dim]+(" + %d"%(n-count) if count<n else "")
			summary = "A perfect cube. Turn it to see every layer." if count==n else "The cube holds %d. Coral beads belong to its next layer."%count
	whole = count==n
	var spacing := minf(1.09,minf(4.5/width,2.6/height))
	if kind=="cube": spacing = minf(0.85,1.92/height)
	for j in n:
		var coord := Vector3.ZERO
		match kind:
			"groups":
				coord = Vector3(j%width,-(j/width),0)
			"square":
				if j<count: coord = Vector3(j%dim,-(j/dim),0)
				elif j-count<dim: coord = Vector3(dim,-(j-count),0)
				else: coord = Vector3(j-count-dim,-dim,0)
			"triangle":
				var row := floori((sqrt(1.0+8*j)-1)*0.5)
				var col := j-(row*(row+1))/2
				coord = Vector3(col+(width-1-row)*0.5,-row,0)
			"cube":
				if j<count:
					coord = Vector3(j%dim,-((j/dim)%dim),j/(dim*dim))
				else:
					var z := j-count
					if z<dim*dim: coord = Vector3(z%dim,-(z/dim),dim)
					elif z<dim*dim+width*dim:
						z -= dim*dim
						coord = Vector3(dim,-(z%dim),z/dim)
					else:
						z -= dim*dim+width*dim
						coord = Vector3(z%width,-dim,z/width)
		coord -= Vector3((width-1)*0.5,-(height-1)*0.5,(depth-1)*0.5)
		goals.append(coord*spacing)
		var color:Color = [GREEN,BLUE,AMBER][(j/(dim*dim))%3] if kind=="cube" else (GREEN if roundi(coord.y+height*0.5-0.5)%2==0 else AMBER)
		paint.append(EXTRA if j>=count else color)
	sizes = [ruler,spacing*(0.329 if kind=="cube" else 0.398)]

func tick(dt:float):
	if not visible: return
	age += dt
	tilt = lerpf(tilt,incline,minf(1,dt*9))
	angle = lerpf(angle,spin,minf(1,dt*9))
	holder.rotation = Vector3(tilt,angle,0)
	holder.scale = Vector3.ONE*(tan(deg_to_rad(cam.fov/2))/tan(deg_to_rad(29)))
	ruler = lerpf(sizes[0],sizes[1],smoothstep(0,0.44,age))
	for j in number:
		var t := smoothstep(0,0.56,age-0.18*j/number)
		var p:Vector3 = previous[j].lerp(goals[j],t)
		p.z += sin(PI*t)*(0.12+0.12*(j%4))
		dots[j] = p
		beads.multimesh.set_instance_color(j,paint[j])
		beads.multimesh.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3.ONE*ruler),p))
