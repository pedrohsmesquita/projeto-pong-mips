.data
VEL_Y:	.float	500.0
VEL_BOLA: .float 550.0
VEL_BOLAY: .float 800.0
METADE_ALTURA: .float 40.0
fim_msg:	.asciiz "FIM\n"

.text
main:
loop_principal:
		li		$v0, 6						# Lê o tempo entre o último frame e o atual em segundos (float)
		syscall
		mov.s	$f12, $f0
		
		li 		$v0, 5						# Lê o inteiro de 32 bits que representa a bola
		syscall
		move	$a0, $v0
		
		li 		$v0, 5						# Lê o inteiro de 32 bits que representa a raquete da direita
		syscall
		move	$a1, $v0
		
		li 		$v0, 5						# Lê o inteiro de 32 bits que representa a raquete da esquerda
		syscall
		move	$a2, $v0
		
		jal		processar_bola
		move	$a0, $v0
		
		jal		verificar_vitoria
		move	$s7, $v0
		
		move	$a0, $a1
		jal		mover_jogador				# Movimentar jogador direita
		move	$s6, $v0
		
		move	$a0, $a2
		jal		mover_jogador				# Movimentar jogador esquerda
		move	$s5, $v0
		
		move	$a0, $s7
		li		$v0, 1						# Retorna bola
		syscall
		
		li   $a0, '\n'
		li   $v0, 11						# Imprime separador de quebra de linha
		syscall
		
		move	$a0, $s6
		li		$v0, 1						# Retorna jogador direita
		syscall	

		li   $a0, '\n'
		li   $v0, 11						# Imprime separador de quebra de linha
		syscall
		
		move	$a0, $s5
		li		$v0, 1						# Retorna jogador esquerda
		syscall	

		li   $a0, '\n'
		li   $v0, 11						# Imprime separador de quebra de linha
		syscall
		
		la   $a0, fim_msg
		li   $v0, 4
		syscall
		
		j		loop_principal
		

mover_jogador:
		# $t0 - Direção (0 não move, 1 para cima, 2 para baixo)
		# $t1 - Posição y da raquete
		
		# Extrair direção (bits 11–10)
		srl		$t0, $a0, 10        # desloca bits 11–10 para 1–0
		andi	$t0, $t0, 0x3       # t0 = direção

		# Extrair posição y (bits 9–0)
		andi	$t1, $a0, 0x3FF     # t1 = y atual

		# Se direção == 0 → não move
		beq		$t0, $zero, fim_calculo

		# Calcular deslocamento em float: delta * VEL_Y
		l.s   $f0, VEL_Y
		mul.s $f2, $f12, $f0     # f2 = delta * VEL_Y

		# Converter para inteiro
		cvt.w.s $f2, $f2
		mfc1  $t2, $f2           # t2 = deslocamento inteiro

		# Aplicar direção
		li		$t3, 2
		beq		$t0, $t3, mover_baixo

		# mover cima (direção == 1)
		sub		$t1, $t1, $t2
		j		checar_limite_superior

mover_baixo:
		add		$t1, $t1, $t2

checar_limite_superior:
		# if y < 16: y = 16
		subi	$t4, $t1, 16
		bgez 	$t4, checar_limite_inferior
		li		$t1, 16
		j		fim_calculo

checar_limite_inferior:
		# if y > 416: y = 416
		li    	$t4, 416
		ble		$t1, $t4, fim_calculo
		move	$t1, $t4

fim_calculo:
		move	$v0, $t1			# Prepara dado para retorno (novo estado do jogador)
		andi	$t4, $a0, 0x000FF000 # Extrai pontuação do jogador
		or		$v0, $v0, $t4		# Atualiza novo estado do jogador com a pontuação
		jr		$ra

processar_bola:
		# ARGUMENTOS:
		# $a0 - bola
		# $a1 - jogador 1
		# $a2 - jogador 2
		# $f12 - variação de tempo (dt)
		#
		# RETORNO:
		# $v0 - Nova bola
		#
		# REGISTRADORES TEMPORÁRIOS:
		# $t0 - posição X da bola
		# $t1 - posição Y da bola
		# $t2 - velocidade Y da bola
		# $t3 - flags (bits 31 e 30)
		# $t4 - deslocamento X da bola
		# $t5 - deslocamento Y da bola
		# $t6-$t7 - temporário
		# $f0–$f3 - floats
		

		# Extrair bits de direção (31 e 30)
		andi	$t3, $a0, 0xC0000000   # 1100...

		# Extrair posição X (bits 9–0)
		andi	$t0, $a0, 0x03FF

		# MOVIMENTO X
		l.s     $f0, VEL_BOLA		# Carrega velocidade da bola em $f0
		mul.s   $f1, $f12, $f0		# dt * VELOCIDADE_BOLA
		cvt.w.s $f1, $f1			# Converte para inteiro
		mfc1    $t4, $f1            # deslocamento X (int)

		andi    $t6, $t3, 0x40000000 # Verifica se o movimenta é para esquerda 0100...
		bnez    $t6, bola_esq		# Pula para se movimentar para esquerda
		add     $t0, $t0, $t4       # Movimento direita 0000...
		j       movimento_y

bola_esq:
		sub     $t0, $t0, $t4

movimento_y:
		# Extrair posição Y (bits 19–10)
		srl     $t1, $a0, 10
		andi    $t1, $t1, 0x03FF

		# Extrair velocidade Y (bits 29–20)
		srl     $t2, $a0, 20
		andi    $t2, $t2, 0x03FF

		# deslocamento Y = velY * delta
		mtc1    $t2, $f0			# Preparando para converter velocidade Y em float
		cvt.s.w $f0, $f0			# Velocidade Y em float ($f0)
		mul.s   $f2, $f12, $f0		# $f2 = velY * delta
		cvt.w.s $f2, $f2			# Converte para inteiro
		mfc1    $t5, $f2			# Deslocamento Y (int) em $t5

		# Aplicar direção Y
		andi    $t6, $t3, 0x80000000 # Verifica se o movimento é para cima 1000...
		bnez    $t6, bola_cima		# Pula para se movimentar para cima
		add     $t1, $t1, $t5       # Movimento para baixo 0000...
		j       checar_limites_y

bola_cima:
		sub     $t1, $t1, $t5

checar_limites_y:
		# Limite superior (y < 16)
		subi	$t6, $t1, 16		# Subtrai canto superior da bola
		bgez    $t6, limite_inferior # Se a subtração anterior for menor que 0, significa que ultrapassou limite superior
		li      $t1, 16				# Traz o canto superior para os limites da tela
		xori    $t3, $t3, 0x80000000# Inverte sentido do movimento em Y (para baixo, 0000...)
		j       colisao_player_d		# Como a colisão foi superior, não precisa verificar os limites inferiores


limite_inferior:
		# Limite inferior (y > 496)
		li      $t6, 496				# Limite inferior da tela em $t6
		addi	$t7, $t1, 16			# Obtem a posição y do canto inferior da bola
		blt     $t1, $t6, colisao_player_d # Se a posição y do canto inferior for maior que o limite da tela (496), significa que ultrapassou o limite inferior
		subi    $t1, $t6, 16			# Corrige a posição y do canto superior da bola				
		xori    $t3, $t3, 0x80000000	# Inverte sentido do movimento em Y (para cima, 1000...)

colisao_player_d:
		andi	$t7, $t3, 0x40000000
		bnez	$t7, colisao_player_e	# Só colide se a bola estiver vindo da esquerda (bit 30 = 0)

		# Colisão X
		li		$t6, 718				# Posição x esquerda da raquete
		addi	$t7, $t0, 16			# Poxição x esquerda da bola + largura da bola
		blt		$t7, $t6, colisao_player_e # Se posição $t7 for menor que $t6, não há colisão
		
		li		$t6, 734				# Posição X esquerda da raquete + largura da raquete
		bgt		$t0, $t6, colisao_player_e # Se posição x esquerda da bola for maior que $t6, não há colisão

		# Colisão Y
		andi    $t6, $a1, 0x03FF	# Posição y do canto superior da raquete
		addi    $t7, $t1, 16		# Posição y do canto inferior da bola
		blt     $t7, $t6, colisao_player_e	# Se a posição y do canto inferior da bola estive fora da posição superior y da raquete, não está no alcance de colidir

		addi    $t6, $t6, 80		# Posição y do canto inferior da raquete
		bgt     $t1, $t6, colisao_player_e	# Se a posição y do canto superior da bola estive fora da posição inferior y da raquete, não está no alcance de colidir
		
		# Colisão confirmada
		xori    $t3, $t3, 0x40000000 # inverte dirX
		li		$t0, 702			# Afasta bola para evitar múltiplas colisões
		
		andi    $t7, $a1, 0x03FF	# Armazena posição superior Y da raquete que bateu
		j		prosseguir_colisao

colisao_player_e:
		andi	$t7, $t3, 0x40000000
		beqz	$t7, montar			# Só pode colidir se vier da direita (bit 30 = 1)
		
		# Colisão X
		li      $t6, 50				# Posição X do canto esquerdo da raquete
		blt		$t0, $t6, montar	# Verifica se não passou completamente pela raquete
		
		li		$t6, 66				# Posição X do canto direito da raquete
		bge     $t0, $t6, montar	# Verifica se a bola ainda não chegou na face da raquete

		# Colisão Y
		andi    $t6, $a2, 0x03FF	# Posição y do canto superior da raquete
		addi    $t7, $t1, 16		# Posição y do canto inferior da bola
		blt     $t7, $t6, montar	# Se a posição y do canto inferior da bola estive fora da posição superior y da raquete, não está no alcance de colidir

		addi    $t6, $t6, 80		# Posição y do canto inferior da raquete
		bgt     $t1, $t6, montar	# Se a posição y do canto superior da bola estive fora da posição inferior y da raquete, não está no alcance de colidir
		
		# Colisão confirmada
		xori    $t3, $t3, 0x40000000 # inverte dirX
		li		$t0, 66				# Afasta bola para evitar múltiplas colisões
		andi    $t7, $a2, 0x03FF	# Armazena posição superior Y da raquete que bateu

prosseguir_colisao:
		# Ajustar velocidade Y conforme impacto
		addi    $t6, $t1, 8			# centro Y bola
		addi    $t7, $t7, 40		# centro Y raquete
		sub     $t6, $t6, $t7		# Cálcula a diferença entre os centros

		mtc1    $t6, $f0			# Joga no registrador para converter para float
		cvt.s.w $f0, $f0			# Converte para float a diferença entre os centros
		l.s		$f1, METADE_ALTURA	# Carrega metade da altura da raquete em float
		div.s	$f0, $f0, $f1		# Divide diferença entre os centros pela metade da altura
		l.s     $f1, VEL_BOLAY		# Carrega a velocidade da bola em $f1
		mul.s   $f0, $f0, $f1		# Multiplica DIFERENÇA_CENTRO/(H/2) * VELOCIDADE_BOLA
		cvt.w.s $f0, $f0			# Converte para int
		mfc1    $t2, $f0			# Joga no registrador a nova velocidade Y
		bltz	$t2, velocidade_negativa
		j		velocidade_positiva
		
velocidade_negativa:
		sub		$t2, $zero, $t2
		
velocidade_positiva:
		li		$t6, 1023
		ble		$t2, $t6, montar
		li		$t2, 1023

montar:
		# Reempacotar estado da bola
		li      $v0, 0
		or      $v0, $v0, $t3

		sll     $t2, $t2, 20
		andi	$t2, $t2, 0x3FF00000
		or      $v0, $v0, $t2

		sll     $t1, $t1, 10
		andi	$t1, $t1, 0x000FFC00
		or      $v0, $v0, $t1
		
		andi	$t0, $t0, 0x000003FF
		or      $v0, $v0, $t0

		jr      $ra

verificar_vitoria:
		# ARGUMENTOS:
		# $a0 - bola
		# $a1 - jogador 1 (direita)
		# $a2 - jogador 2 (esquerda)
		#
		# RETORNO:
		# $v0 - nova bola
		#
		# REGISTRADORES TEMPORÁRIOS:
		# $t0 - posição X da bola
		# $t1 - flag de direção (bit 30)
		# $t2 - pontuação extraída
		# $t3 - nova bola temporária
		# $t4 - registrador temporário

		# Extrair posição X da bola (bits 9-0)
		andi    $t0, $a0, 0x03FF
		
		# Verificar se a bola saiu da tela (X > 768)
		li      $t4, 768				# Carrega $t4 com a largura da tela 
		ble     $t0, $t4, sem_ponto		# Se X <= 768, bola ainda está na tela e não há pontuação para marca
		
		# Daqui em diante é determinar quem pontuou
		andi    $t1, $a0, 0x40000000	# Extrai bit 30 (direção horizontal)
		beqz    $t1, ponto_esquerda		# Se bit 30 = 0 (direita), jogador esquerdo pontuou. Caso contrário, o jogador direito pontuou
		
ponto_direita:
		# Extrai pontuação do jogador 1 (bits 19-12)
		srl     $t2, $a1, 12			# Desloca para direita 12 posições
		andi    $t2, $t2, 0xFF			# Isola os 8 bits da pontuação
		
		# Incrementa pontuação
		addi    $t2, $t2, 1
		
		# Garantir que não exceda 255 (overflow)
		li      $t4, 255
		ble     $t2, $t4, atualizar_jogador1 #Se $t2 <= $t4, dê o salto
		li      $t2, 255				# Limita a 255
		
atualizar_jogador1:
		# Atualizando jogador 1 com nova pontuação
		andi    $a1, $a1, 0xFFF00FFF	# Desliga os bits 19-12 do jogador 1
		sll     $t2, $t2, 12			# Coloca pontuação nos bits 19-12
		or      $a1, $a1, $t2			# Atualiza pontuação do jogador 1
		
		# Preparando novo estado da bola
		li      $v0, 0x40000000			# Liga o bit 30 para a bola se mover para a esquerda (vencedor é quem saca)
		j       resetar_bola

ponto_esquerda:
		# Extrai pontuação do jogador 2 (bits 19-12)
		srl     $t2, $a2, 12			# Desloca para direita 12 posições
		andi    $t2, $t2, 0xFF			# Isola os 8 bits da pontuação
		
		# Incrementa pontuação
		addi    $t2, $t2, 1
		
		# Garantir que não exceda 255 (overflow)
		li      $t4, 255
		ble     $t2, $t4, atualizar_jogador2 #Se $t2 <= $t4, dê o salto
		li      $t2, 255				# Limita a 255
		
atualizar_jogador2:
		# Atualizando jogador 2 com nova pontuação
		andi    $a2, $a2, 0xFFF00FFF	# MDesliga os bits 19-12 do jogador 2
		sll     $t2, $t2, 12			# Coloca pontuação nos bits 19-12
		or      $a2, $a2, $t2			# Atualiza pontuação do jogador 2
		
		# Preparando novo estado da bola
		li      $v0, 0x00000000			# Desliga o bit 30 para a bola se mover para a direita (vencedor é quem saca)

resetar_bola:
		li      $t3, 248				# Define posição Y no "centro" da tela
		sll     $t3, $t3, 10			# Desloca para bits 19-10
		or      $v0, $v0, $t3			# Atualiza em $v0
		
		li      $t3, 376				# Define a posição X no "centro" da tela
		or      $v0, $v0, $t3			# Atualiza em $v0
		# Os outros bits da bola estarão zerados
		jr      $ra

sem_ponto:
		move    $v0, $a0				# Bola inalterada
		jr      $ra