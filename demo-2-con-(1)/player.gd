extends CharacterBody2D

const VELOCIDADE = 200.0
const FORCA_PULO = -400.0
const TIRO_SCENE = preload("res://tiro.tscn")
const SOM_NORMAL = preload("res://audio/tiro_normal.mp3")

@onready var som_dano = $SomDano

@export var atraso_som_carga: float = 0.15
var som_carga_tocando: bool = false

@onready var som_tiro = $SomTiro
@onready var som_carga = $SomCarga

@export var tempo_para_carregar: float = 1.5

signal vida_mudou(atual, maxima)
signal estrelas_mudaram(total)
var estrelas : int = 0
signal morreu

@export var vida_max: float = 5.0
var vida: float
var morto: bool = false
var tempo_dano: float = 0.0
var tempo_invencivel: float = 0.0

var gravidade = ProjectSettings.get_setting("physics/2d/default_gravity")
var tempo_pressionado: float = 0.0
var esta_segurando: bool = false
var tempo_pose_tiro: float = 0.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var ponta: Marker2D = $Ponta
@onready var colisao: CollisionShape2D = $CollisionShape2D
@onready var colisao_hurtbox: CollisionShape2D = $Hurtbox/CollisionShape2D

var agachado: bool = false
var forma_espaco_levantar: RectangleShape2D
var posicao_espaco_levantar: Vector2
var tamanho_colisao_em_pe: Vector2
var posicao_colisao_em_pe: Vector2
var tamanho_hurtbox_em_pe: Vector2
var posicao_hurtbox_em_pe: Vector2
var posicao_ponta_em_pe: Vector2

func _ready() -> void:
	colisao.shape = colisao.shape.duplicate()
	colisao_hurtbox.shape = colisao_hurtbox.shape.duplicate()
	tamanho_colisao_em_pe = (colisao.shape as RectangleShape2D).size
	posicao_colisao_em_pe = colisao.position
	var altura_agachada: float = minf(28.0, tamanho_colisao_em_pe.y)
	forma_espaco_levantar = RectangleShape2D.new()
	forma_espaco_levantar.size = Vector2(tamanho_colisao_em_pe.x, tamanho_colisao_em_pe.y - altura_agachada)
	posicao_espaco_levantar = posicao_colisao_em_pe - Vector2(0, altura_agachada / 2.0)
	tamanho_hurtbox_em_pe = (colisao_hurtbox.shape as RectangleShape2D).size
	posicao_hurtbox_em_pe = colisao_hurtbox.position
	posicao_ponta_em_pe = ponta.position
	vida = vida_max
	add_to_group("jogador")
	estrelas = GameManager.total_estrelas
	estrelas_mudaram.emit(estrelas)

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravidade * delta

	var direcao: float = 0.0
	if morto:
		velocity.x = 0.0
	elif tempo_dano <= 0:
		_atualizar_agachamento(Input.is_action_pressed("down") and is_on_floor())
		if Input.is_action_just_pressed("jump") and is_on_floor() and not agachado:
			velocity.y = FORCA_PULO
		if not agachado:
			direcao = Input.get_axis("walk_left", "walk_right")
			if is_zero_approx(direcao):
				direcao = Input.get_axis("ui_left", "ui_right")
		else:
			var olhar: float = Input.get_axis("walk_left", "walk_right")
			if is_zero_approx(olhar):
				olhar = Input.get_axis("ui_left", "ui_right")
			if not is_zero_approx(olhar):
				anim.flip_h = olhar < 0.0
		velocity.x = direcao * VELOCIDADE

	tempo_dano = max(tempo_dano - delta, 0.0)
	tempo_pose_tiro = max(tempo_pose_tiro - delta, 0.0)
	atualizar_invencibilidade(delta)
	atualizar_animacao(direcao)
	move_and_slide()

func _process(delta: float) -> void:
	if esta_segurando:
		tempo_pressionado += delta
		if not som_carga_tocando and tempo_pressionado >= atraso_som_carga:
			som_carga_tocando = true
			som_carga.play(1.2)

func _unhandled_input(event: InputEvent) -> void:
	if morto:
		return
	if event.is_action_pressed("atirar") and tempo_dano <= 0:
		esta_segurando = true
		tempo_pressionado = 0.0
		som_carga_tocando = false
	elif event.is_action_released("atirar") and esta_segurando:
		esta_segurando = false
		som_carga.stop()
		som_carga_tocando = false
		atirar(tempo_pressionado >= tempo_para_carregar)

func atirar(carregado: bool) -> void:
	var dir = -1 if anim.flip_h else 1
	var instancia_tiro = TIRO_SCENE.instantiate()

	instancia_tiro.eh_carregado = carregado
	instancia_tiro.direcao = Vector2(dir, 0)

	get_tree().current_scene.add_child(instancia_tiro)

	instancia_tiro.global_position = global_position + Vector2(ponta.position.x * dir, ponta.position.y)

	som_tiro.stream = SOM_NORMAL
	som_tiro.play(0.67)

	tempo_pose_tiro = 0.38

func atualizar_animacao(direcao: float):
	if morto or tempo_dano > 0:
		anim.play("dano")
		return

	if direcao != 0:
		anim.flip_h = direcao < 0

	# A pose de tiro só aparece com o personagem parado no chão;
	# pular, cair e correr têm prioridade sobre ela.
	var atirando: bool = esta_segurando or tempo_pose_tiro > 0.0

	if agachado and is_on_floor():
		anim.play("agachado")
	elif not is_on_floor():
		if velocity.y < 0:
			anim.play("pular")
		else:
			anim.play("cair")
	elif not is_zero_approx(direcao):
		anim.play("correr")
	elif atirando:
		anim.play("atirar")
	else:
		anim.play("parado")

func _atualizar_agachamento(deve_agachar: bool) -> void:
	if deve_agachar == agachado:
		return
	if not deve_agachar and not _pode_levantar():
		return

	agachado = deve_agachar
	var forma_corpo := colisao.shape as RectangleShape2D
	var forma_hurtbox := colisao_hurtbox.shape as RectangleShape2D
	if agachado:
		var altura_corpo: float = minf(28.0, tamanho_colisao_em_pe.y)
		var altura_hurtbox: float = minf(24.0, tamanho_hurtbox_em_pe.y)
		forma_corpo.size = Vector2(tamanho_colisao_em_pe.x, altura_corpo)
		colisao.position = posicao_colisao_em_pe + Vector2(0, (tamanho_colisao_em_pe.y - altura_corpo) / 2.0)
		forma_hurtbox.size = Vector2(tamanho_hurtbox_em_pe.x, altura_hurtbox)
		colisao_hurtbox.position = posicao_hurtbox_em_pe + Vector2(0, (tamanho_hurtbox_em_pe.y - altura_hurtbox) / 2.0)
		ponta.position = posicao_ponta_em_pe + Vector2(0, 20)
	else:
		forma_corpo.size = tamanho_colisao_em_pe
		colisao.position = posicao_colisao_em_pe
		forma_hurtbox.size = tamanho_hurtbox_em_pe
		colisao_hurtbox.position = posicao_hurtbox_em_pe
		ponta.position = posicao_ponta_em_pe

func _pode_levantar() -> bool:
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma_espaco_levantar
	consulta.transform = global_transform * Transform2D(0.0, posicao_espaco_levantar)
	consulta.collision_mask = collision_mask
	consulta.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(consulta, 1).is_empty()

func levar_dano(valor: float):
	if morto or tempo_invencivel > 0:
		return
	vida = max(vida - valor, 0.0)
	vida_mudou.emit(vida, vida_max)
	som_dano.play()
	esta_segurando = false
	som_carga.stop()
	som_carga_tocando = false
	if vida <= 0:
		morrer()
		return
	tempo_dano = 0.3
	tempo_invencivel = 1.0
	var lado = 1 if anim.flip_h else -1
	velocity = Vector2(lado * 120, -150)

func morrer():
	morto = true
	morreu.emit()
	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_file("res://game_over.tscn")

func atualizar_invencibilidade(delta):
	if tempo_invencivel > 0:
		tempo_invencivel = max(tempo_invencivel - delta, 0.0)
		anim.modulate.a = 0.35 if int(tempo_invencivel * 20) % 2 == 0 else 1.0
	else:
		anim.modulate.a = 1.0

func coletar_estrela(valor: int) -> void:
	GameManager.adicionar_estrelas(valor)
	estrelas = GameManager.total_estrelas
	estrelas_mudaram.emit(estrelas)
