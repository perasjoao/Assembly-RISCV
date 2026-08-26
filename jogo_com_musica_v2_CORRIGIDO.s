#==================================VARIAVEIS GERAIS==========================================================
.data
POSI_BONECO: 	.half 0,0
SAVE_POSI:	.half 0,0
INIMIGO_TIRO:	.half 0,0
SAVE_INIMIGO_TIRO:
		.half 0,0
BALA:		.half 0,0
SAVE_BALA:	.half 0,0
INIMIGO_TIRO_VIVO:
		.half 0	
BALA_SE_MOVEU:	.half 0
INIMIGO_SEGUE: 	.half 160,120
INIMIGO_SEGUE_ATACOU:
		.half 0
SAVE_INIMIGO_SEGUE: 
		.half 0,0
PARAMETRO_SEGUIDA: 
		.half 1
INIMIGO_SEGUE_VIVO:
		.half 0
FASE_STATE:
		.half 0
QUANTIDADE_MOEDAS:
		.half 0
VITORIA_FLAG:
		.half 0
# Flag da espada (0 = nÃ£o pegou / 1 = pegou)
PEGOU_ESPADA: .word 0

# Onde estÃ¡ a espada (16Ã—16)
ESPADA_X: .word 160
ESPADA_Y: .word 180

# Dano base do jogador
DANO_JOGADOR: .word 1
# Flag da passagem secreta (0 = fechada / 1 = aberta)
PEGOU_BOLA: .word 0

# PosiÃ§Ã£o da bola no campo (16Ã—16)
BOLA_X: .word 188
BOLA_Y: .word 123


# ================ VARIAVEIS DA MUSICA ================
.align 2
indice_nota:   .word 0       # Indice atual no array
ultimo_tempo:  .word 0       # Ultimo clock registrado
duracao_atual: .word 0       # Duracao da nota atual em ms

# Musica tema (nota, duracao em ms, ..., -1 para fim)
musica_tema: .word 67,300,67,150,69,150,71,300,69,150,67,150,65,400,65,200,67,300,67,150,69,150,71,300,72,150,71,150,69,600,67,300,69,300,71,300,72,150,71,150,69,300,67,300,65,300,64,150,65,150,67,600,67,300,69,300,71,400,72,200,74,300,72,150,71,150,69,300,71,150,72,150,74,400,72,200,71,300,69,300,67,300,65,150,64,150,62,300,64,300,65,600,69,300,71,300,72,300,71,150,69,150,67,300,69,150,67,150,65,400,67,200,69,300,71,300,72,600,74,300,72,300,71,400,69,200,67,900,-1,-1

# ================ VARIAVEIS DO SOM DE MOEDA/ITEM ================
.align 2
TAMANHO_SOM_MOEDA: .word 6
NOTAS_MOEDA: .word 64,60,67,60,71,80,76,100,79,80,84,120

# ================ SOM DE VITÓRIA ================
.align 2
TAMANHO_SOM_VITORIA: .word 8
NOTAS_VITORIA: .word 60,100,64,100,67,100,72,150,67,100,72,150,76,200,79,300

# ================ SOM DE MORTE/DANO ================
.align 2
TAMANHO_SOM_MORTE: .word 4
NOTAS_MORTE: .word 60,100,55,100,50,100,45,200

.text


#======================================================CODIGO===================================================================
MENU:			la a0, menupsc
			li a1, 0
			li a2, 0
			li a3, 0
			call PRINT
			li a3, 1
			call PRINT
			
			# Inicializa a mÃºsica
			call INIT_MUSICA
			
MENU_LOOP:		# Atualiza a mÃºsica em background
			call TOCA_MUSICA
			
			li t1, 0xFF200000
			lw t0, 0(t1)
			andi t0, t0, 0x0001
			beq t0, zero, MENU_LOOP
			lw t2, 4(t1)
			
			li t0, ' '
			beq t2,t0, SETUP_GERAL
			j MENU_LOOP

SETUP_GERAL:
			li s9, 10
			li s7, 10
			li s8, 50
			li s5, 0
			li s3, 0
			li s4, 0
			li s2, 0
			la t0, FASE_STATE
			lh t1, 0(t0)
			
			li t2, 0
			beq t1, t2, SETUP_FASE_0
			
			li t2, 1
			beq t1, t2, SETUP_FASE_1
			
			li t2, 2
			beq t1, t2, SETUP_FASE_2
#======================================FASE 0===============================================================================
SETUP_FASE_0:
			li s9, 10
			li s5, 0
			la a0, estadiomapa1.1
			li a1, 0
			li a2, 0
			li a3, 0
			call PRINT
			li a3, 1
			call PRINT
GAME_LOOP_0:	
			# Toca mÃºsica em background
			call TOCA_MUSICA
			
			call MOVE0
			xori s0, s0, 1
		
			la t0, POSI_BONECO
			
			la a0, personagem.2
			lh a1, 0(t0)
			lh a2, 2(t0)
			mv a3, s0
			call PRINT
			
			li t0, 0xFF200604
			sw s0, 0(t0)
			
			la t0, SAVE_POSI
		
			la t0, PEGOU_BOLA
			lw t1, 0(t0)
			beqz t1, MAPA_FECHADO
			
			MAPA_ABERTO:
			    la a0, estadiomapa1.1
			    j PRINT_MAPA
			
			MAPA_FECHADO:
			    la a0, estadiomapa1fechado
			
			PRINT_MAPA:
			    li a1, 0
			    li a2, 0
			    mv a3, s0
			    xori a3, a3, 1
			    call PRINT

			
			j GAME_LOOP_0

FIM: ret

#================================ MOVIMENTAÃ‡ÃƒO PERSONAGEM DA FASE 0=======================================================================			
MOVE0:			li t1, 0xFF200000
			lw t0, 0(t1)
			andi t0, t0, 0x0001
			beq t0, zero, FIM
			lw t2, 4(t1)
			
			li t0, 'w'
			beq t2,t0,  UP
			
			li t0, 'a'
			beq t2,t0,  LEFT
			
			li t0, 'd'
			beq t2, t0, RIGHT
			
			li t0, 's'
			beq t2,t0,  DOWN
			li t0, 'e'
			beq t2,t0,  ATAQUE_CAMPO
			
			j GAME_LOOP_0
			

FIX_DIFX:
    sub t2, t0, t3

TESTA_DIFY:
    li t5, 16
    bgt t2, t5, VOLTA_CAMPO     # longe no X

    # |playerY âˆ’ bolaY|
    sub t2, t4, t1
    blt t2, zero, FIX_DIFY
    j PERTO_BOLA

FIX_DIFY:
    sub t2, t1, t4

PERTO_BOLA:
    bgt t2, t5, VOLTA_CAMPO     # longe no Y

    ####################################
    # Jogador estÃ¡ perto da bola       #
    ####################################

PEGAR_BOLA:
    # Marca que pegou
    la t0, PEGOU_BOLA
    li t1, 1
    sw t1, 0(t0)
    
    # *** TOCA SOM DE ITEM COLETADO ***
    call SOM_MOEDA

    # Desenha o mapa do estÃ¡dio com a passagem aberta
    la a0, estadiomapa1.1   # <<< troque pelo nome real se for outro
    li a1, 0
    li a2, 0
    li a3, 0
    call PRINT

    j VOLTA_CAMPO


VOLTA_CAMPO:
    j GAME_LOOP_0

			
#                                  !!!!!!!!FASE 1!!!!!!!!!



SETUP_FASE_1:
			la t0, INIMIGO_TIRO_VIVO
			lh t1, 0(t0)
			bnez t1, PROXIMO_1
			li s8, 50
PROXIMO_1:		li s7, 10
			li s3, 0
			li s4, 0
			li s2, 0
			la a0, rua
			li a1, 0
			li a2, 0
			li a3, 0
			call PRINT
			li a3, 1
			call PRINT

GAME_LOOP_1:
			# Toca mÃºsica em background
			call TOCA_MUSICA
			
			call MOVE1
			la t0, INIMIGO_TIRO_VIVO
			lh t1, 0(t0)
			bnez t1, PRINTA_PERSONAGEM_FASE_1
			call MOVE_INIMIGO_1
			call TIRO

PRINTA_PERSONAGEM_FASE_1:
			xori s0, s0, 1
		
			la t0, POSI_BONECO
			la t1, INIMIGO_TIRO
			lw t2, 0(t0)
			lw t3,0(t1)
			bne  t2, t3, PODE_PRINTAR_1
			la t1, SAVE_POSI
			lw t3, 0(t1)
			sw t3, 0(t0)
		
PODE_PRINTAR_1:		la a0, personagem.2
			lh a1, 0(t0)
			lh a2, 2(t0)
			mv a3, s0
			call PRINT
			
PRINTA_INIMIGO_TIRO:	la t0, INIMIGO_TIRO
			
			la a0, inimigo1
			lh a1, 0(t0)
			lh a2, 2(t0)
			mv a3, s0
			blez s8, COBRE_INIMIGO_1
			call PRINT
			
			blez s8, GAME_LOOP_1
			la t0, BALA
			
			la a0, bala
			lh a1, 0(t0)
			lh a2, 2(t0)
			mv a3, s0
			call PRINT
			
			li t0, 0xFF200604
			sw s0, 0(t0)
		
			la t0, SAVE_POSI
		
			la a0, rua
			lh a1, 0(t0)
			lh a2, 2(t0)
		
			mv a3, s0
			xori a3, a3, 1
			call PRINT

COBRE_INIMIGO_1:
			li t0, 0xFF200604
			sw s0, 0(t0)
		
			la t0, SAVE_INIMIGO_TIRO
		
			la a0, rua
			lh a1, 0(t0)
			lh a2, 2(t0)
		
			mv a3, s0
			xori a3, a3, 1
			call PRINT
			
			li t0, 0xFF200604
			sw s0, 0(t0)
		
			la t0, SAVE_BALA
		
			la a0, rua
			li a1, 0
			li a2, 0
			
			mv a3, s0
			xori a3, a3, 1
			call PRINT
			
			j GAME_LOOP_1
			
MOVE1:		
			li t1, 0xFF200000
			lw t0, 0(t1)
			andi t0, t0, 0x0001
			beq t0, zero, FIM
			lw t2, 4(t1)
			
			li t0, 'w'
			beq t2,t0,  UP
			
			li t0, 'a'
			beq t2,t0,  LEFT
			
			li t0, 'd'
			beq t2, t0, RIGHT
			
			li t0, 's'
			beq t2,t0,  DOWN
			
			li t0, 'e'
			beq t2, t0, ATAQUE1
			
			ATAQUE1:
			    la t0, INIMIGO_TIRO
			    la t1, POSI_BONECO
			    lh t2, 0(t0)        # inimigo.x
			    lh t3, 0(t1)        # player.x
			    addi t3, t3, -20
			    blt t2, t3, INIMIGO_SEM_DANO_1
			    addi t3, t3, 40
			    bgt t2, t3, INIMIGO_SEM_DANO_1
			
			    lh t2, 2(t0)        # inimigo.y
			    lh t3, 2(t1)        # player.y
			    addi t3, t3, -20
			    blt t2, t3, INIMIGO_SEM_DANO_1
			    addi t3, t3, 40
			    bgt t2, t3, INIMIGO_SEM_DANO_1
			
			    # -------- calcula dano dinÃ¢mico ----------
			    la t0, PEGOU_ESPADA
			    lw t0, 0(t0)        # t0 = 0/1
			    la t1, DANO_JOGADOR
			    lw t1, 0(t1)        # t1 = dano base
			
			    beqz t0, ATAQUE1_OK # se nÃ£o pegou, usa dano base
			    slli t1, t1, 1      # se pegou, dobra o dano
			
			ATAQUE1_OK:
			    sub s8, s8, t1      # s8 = s8 - dano
			    blez s8, INMIGO_MORTO_1
			
			INIMIGO_SEM_DANO_1:
			    ret
			
			INMIGO_MORTO_1:
			    mv s8, zero
			    la t0, INIMIGO_TIRO_VIVO
			    li t1, 1
			    sh t1, 0(t0)
			    ret
		

FIM_CICLO:
			addi s2, s2, 1
			ret

FIM_IDA:		
			li s1,1
			li s2, 0
			ret

FIM_VOLTA:
			li s1, 0
			li s2, 0
			ret
			
MOVE_INIMIGO_1:		li t5, 1
			beq s1, t5,MOVE_VOLT
			li t5, 1000
			rem t5, s2, t5
			bnez t5, FIM_CICLO
			la t0, INIMIGO_TIRO
			la t1, SAVE_INIMIGO_TIRO
			lw t2, 0(t0)
			sw t2, 0(t1)
			
			li t3, 320
			lh t1, 0(t0)
			addi t1, t1, +20
			bge t1, t3, FIM_IDA
			sh t1, 0(t0)
			addi s2, s2, 1
			ret
		
MOVE_VOLT:		
			li t5, 1
			rem t5, s2, t5
			bnez t5, FIM_CICLO
			la t0, INIMIGO_TIRO
			la t1, SAVE_INIMIGO_TIRO
			lw t2, 0(t0)
			sw t2, 0(t1)
			
			li t3, 0
			lh t1, 0(t0)
			addi t1, t1, -20
			ble t1, t3, FIM_VOLTA
			sh t1, 0(t0)
			addi s2, s2, 1
			ret

FIM_BALA1:		
			li s4, 0
			li s3, 0
			ret
			
FIM_BALA2:		addi s3, s3, 1
			la t0, BALA_SE_MOVEU
			li t1, 0
			sh t1, 0(t0)	
			ret
			
TIRO:			bnez s4, ANDA
			li s4, 1
			li t5, 200
			rem t5, s3, t5
			bnez t5, FIM_BALA2
			la t0, INIMIGO_TIRO
			la t1, BALA 
			la t3, SAVE_BALA
			lw t2, 0(t1)
			sw t2, 0(t3)
			lh t2, 0(t0)
			sh t2, 0(t1)
			lh t2, 2(t0)
			addi t2, t2, 30
			sh t2, 2(t1)
			addi s3, s3, 1
			ret
			
ANDA:			
			li t5, 40
			rem t5, s3, t5
			bnez t5, FIM_BALA2
			la t0, BALA_SE_MOVEU
			li t1, 1
			sh t1, 0(t0)
			la t0, SAVE_BALA
			la t1, BALA
			lw t2, 0(t1)
			sw t2, 0(t0)
			la t0, BALA
			lh t1, 2(t0)
			addi t1, t1, 20
			li t3, 240
			bge t1, t3, FIM_BALA1
			sh t1, 2(t0)
			addi s3, s3, 1

			la t0, INIMIGO_TIRO_VIVO
			lh t1, 0(t0)
			bnez t1, NAO_TOMOU_DANO1
			la t0, BALA
			la t1, POSI_BONECO
			lh t2, 0(t0)
			lh t3, 0(t1)
			addi t2, t2, -10
			blt t3,t2, NAO_TOMOU_DANO1
			addi t2, t2, 20
			bgt t3, t2,NAO_TOMOU_DANO1
			lh t2, 2(t0)
			lh t3, 2(t1)
			addi t2, t2, -20
			blt t3,t2, NAO_TOMOU_DANO1
			addi t2, t2, 40
			bgt t3, t2,NAO_TOMOU_DANO1
			addi s7, s7, -2
			beqz s7, MORREU
			ret

NAO_TOMOU_DANO1:		ret

#===================================================================================================================================

#	                           !!!!!! FASE 2!!!!!!!!!!!!!!!!!!!!!

SETUP_FASE_2:		
			la t0, POSI_BONECO
			li t1, 0
			sh t1, 0(t0)
			li t1, 120
			sh t1, 2(t0)
			la t0, INIMIGO_SEGUE
			li t1, 160
			sh t1, 0(t0)
			li t1, 120
			sh t1, 2(t0)
			
			la t0, INIMIGO_SEGUE_VIVO
			lh t1, 0(t0)
			bnez t1, PROXIMO_2			
			li s9, 10
PROXIMO_2:		li s7, 10
			li s5, 0
			la a0, estadiomapa2
			li a1, 0
			li a2, 0
			li a3, 0
			call PRINT
			li a3, 1
			call PRINT
			
GAME_LOOP_2:		
			# Verifica se ganhou o jogo (inimigo morreu)
			la t0, INIMIGO_SEGUE_VIVO
			lh t1, 0(t0)
			bnez t1, VERIFICA_VITORIA_COMPLETA
			j CONTINUA_GAME_LOOP_2

VERIFICA_VITORIA_COMPLETA:
			# Se inimigo está morto, vai para tela de vitória
			j TELA_VITORIA

CONTINUA_GAME_LOOP_2:
			# Toca mÃºsica em background
			call TOCA_MUSICA
			
			call MOVE2
			la t0, INIMIGO_SEGUE_VIVO
			lh t1, 0(t0)
			bnez t1, PRINTA_PERSONAGEM
			call PERSEGUE_HORIZONTAL
			call PERSEGUE_VERTICAL
			
PRINTA_PERSONAGEM:
			xori s0, s0, 1
			
			la t0, POSI_BONECO
			
			la t1, INIMIGO_SEGUE
			lw t2, 0(t0)
			lw t3,0(t1)
			bne  t2, t3, PODE_PRINTAR_2
			la t1, SAVE_POSI
			lw t3, 0(t1)
			sw t3, 0(t0)
			
PODE_PRINTAR_2:		la a0, personagem.2
			lh a1, 0(t0)
			lh a2, 2(t0)
			mv a3, s0
			call PRINT
			
			li t0, 0xFF200604
			sw s0, 0(t0)

			la t0, PARAMETRO_SEGUIDA
			lh t1, 0(t0)
			beqz   t1, GAME_LOOP_2
			
			la t0, INIMIGO_SEGUE
			
			la t1, INIMIGO_SEGUE_ATACOU
			lh t2, 0(t1)
			beqz t2, CONTINUA_PRINT_SEGUE
			la a0, ataque_remo
		 	lh a1, 0(t0)
			lh a2, 2(t0)
			mv a3, s0
			blez s9, COBRE_INIMIGO_SEGUE
			call PRINT
			j COBRE_ATAQUE
			
			
CONTINUA_PRINT_SEGUE:	la a0, inimigoremo
		 	lh a1, 0(t0)
			lh a2, 2(t0)
			mv a3, s0
			blez s9, COBRE_INIMIGO_SEGUE
			call PRINT

COBRE_ATAQUE:		la t0, SAVE_POSI
		
			la a0, estadiomapa2
			lh a1, 0(t0)
			lh a2, 2(t0)
			
			mv a3, s0
			xori a3, a3, 1
			call PRINT

COBRE_INIMIGO_SEGUE:
			li t0, 0xFF200604
			sw s0, 0(t0)
			
			la t0, SAVE_INIMIGO_SEGUE
			
			la a0, estadiomapa2
			li a1, 0
			li a2, 0
			
			mv a3, s0
			xori a3, a3, 1
			call PRINT
			
			j GAME_LOOP_2
			
MOVE2:			li t1, 0xFF200000
			lw t0, 0(t1)
			andi t0, t0, 0x0001
			beq t0, zero, FIM
			lw t2, 4(t1)
			
			li t0, 'w'
			beq t2,t0,  UP
			
			li t0, 'a'
			beq t2,t0,  LEFT
			
			li t0, 'd'
			beq t2, t0, RIGHT
			
			li t0, 's'
			beq t2,t0,  DOWN
			
			li t0, 'e'
			beq t2, t0, ATAQUE2

ATAQUE2:
    la t0, INIMIGO_SEGUE
    la t1, POSI_BONECO
    lh t2, 0(t0)        # inimigo.x
    lh t3, 0(t1)        # player.x
    addi t3, t3, -40
    blt t2, t3, INIMIGO_SEM_DANO_2
    addi t3, t3, 80
    bgt t2, t3, INIMIGO_SEM_DANO_2

    lh t2, 2(t0)        # inimigo.y
    lh t3, 2(t1)        # player.y
    addi t3, t3, -40
    blt t2, t3, INIMIGO_SEM_DANO_2
    addi t3, t3, 80
    bgt t2, t3, INIMIGO_SEM_DANO_2

    # calcula dano (mesma rotina)
    la t0, PEGOU_ESPADA
    lw t0, 0(t0)
    la t1, DANO_JOGADOR
    lw t1, 0(t1)
    beqz t0, ATAQUE2_OK
    slli t1, t1, 1

ATAQUE2_OK:
    sub s9, s9, t1      # s9 = s9 - dano
    blez s9, INMIGO_MORTO_2

INIMIGO_SEM_DANO_2:
    ret

INMIGO_MORTO_2:
    mv s9, zero
    la t0, INIMIGO_SEGUE_VIVO
    li t1, 1
    sh t1, 0(t0)
    
    # ADICIONA: Marca flag de vitória e vai para tela de vitória
    la t0, VITORIA_FLAG
    li t1, 1
    sh t1, 0(t0)
    j TELA_VITORIA



PERSEGUE_HORIZONTAL:
			li t5, 100
			rem t5, s5, t5
			bnez t5, FIM_SEM_PERSEGUE
			la t0, PARAMETRO_SEGUIDA
			sh zero, 0(t0)
			la t0, POSI_BONECO
			lh t1, 0(t0)
			la t0,INIMIGO_SEGUE
			lh t2, 0(t0)
			beq t1,t2,FIM
			blt t2, t1, PERSEGUE_DIREITA
			bgt t2, t1, PERSEGUE_ESQUERDA
		
PERSEGUE_DIREITA:
			la t0, INIMIGO_SEGUE
			la t1, SAVE_INIMIGO_SEGUE
			lw t2, 0(t0)
			sw t2, 0(t1)
			lh t1, 0(t0)
			addi t1, t1, 20
			sh t1, 0(t0)
			j FIM_PERSEGUE
PERSEGUE_ESQUERDA:
			la t0, INIMIGO_SEGUE
			la t1, SAVE_INIMIGO_SEGUE
			lw t2, 0(t0)
			sw t2, 0(t1)
			la t0, INIMIGO_SEGUE
			lh t1, 0(t0)
			addi t1, t1, -20
			sh t1, 0(t0)
			j FIM_PERSEGUE
	
PERSEGUE_VERTICAL:
			li t5, 2000
			rem t5, s5, t5
			addi s5, s5, 1
			bnez t5, FIM_SEM_PERSEGUE
			la t0, PARAMETRO_SEGUIDA
			sh zero, 0(t0)
			la t0, POSI_BONECO
			lh t1, 2(t0)
			la t0,INIMIGO_SEGUE
			lh t2, 2(t0)
			beq t1,t2,FIM
			blt t2, t1, PERSEGUE_BAIXO
			bgt t2, t1, PERSEGUE_CIMA
PERSEGUE_BAIXO:
			la t0, INIMIGO_SEGUE
			la t1, SAVE_INIMIGO_SEGUE
			lw t2, 2(t0)
			sw t2, 2(t1)
			la t0, INIMIGO_SEGUE
			lh t1, 2(t0)
			addi t1, t1, +20
			sh t1, 2(t0)
			j FIM_PERSEGUE
PERSEGUE_CIMA:
			la t0, INIMIGO_SEGUE
			la t1, SAVE_INIMIGO_SEGUE
			lw t2, 2(t0)
			sw t2, 2(t1)
			la t0, INIMIGO_SEGUE
			lh t1, 2(t0)
			addi t1, t1, -20
			sh t1, 2(t0)
			j FIM_PERSEGUE
		
FIM_PERSEGUE:	
			la t0, INIMIGO_SEGUE
			la t1, POSI_BONECO
			lh t2, 0(t0)
			lh t3, 0(t1)
			addi t2, t2, -10
			blt, t3, t2, SEM_DANO_PERSEGUE
			addi t2, t2, 20
			bgt t3, t2, SEM_DANO_PERSEGUE
			lh t2, 2(t0)
			lh t3, 2(t1)
			addi t2, t2, -10
			blt, t3, t2, SEM_DANO_PERSEGUE
			addi t2, t2, 20
			bgt t3, t2, SEM_DANO_PERSEGUE
			addi s7, s7, -3
			la t0, INIMIGO_SEGUE_ATACOU
			li t1, 1
			sh t1, 0(t0)
			blez s7, MORREU
			ret 

FIM_SEM_PERSEGUE:
			la t0, PARAMETRO_SEGUIDA
			li t1, 1
			sh t1, 0(t0)
			ret
SEM_DANO_PERSEGUE:
			la t0, INIMIGO_SEGUE_ATACOU
			li t1, 0
			sh t1, 0(t0)
			ret
SETUP_LOJA:
    la t0, PEGOU_ESPADA
    lw t1, 0(t0)
    beqz t1, PRINT_LOJA_COM_ESPADA

PRINT_LOJA_SEM_ESPADA:
    la a0, loja_caverna_sem_espada
    j CONTINUA_SETUP

PRINT_LOJA_COM_ESPADA:
    la a0, loja_caverna

CONTINUA_SETUP:
    li a1, 0
    li a2, 0
    li a3, 0
    call PRINT


GAME_LOOP_LOJA:		
			# Toca mÃºsica em background
			call TOCA_MUSICA
			
			call MOVE_LOJA
			xori s0, s0, 1
		
			la t0, POSI_BONECO
			
			la a0, personagem.2
			lh a1, 0(t0)
			lh a2, 2(t0)
			mv a3, s0
			call PRINT
			
			li t0, 0xFF200604
			sw s0, 0(t0)
			
			la t0, SAVE_POSI
		
			    la t0, PEGOU_ESPADA
		    lw t1, 0(t0)
		
		    beqz t1, DESENHA_LOJA_COM_ESPADA
		
		DESENHA_LOJA_SEM_ESPADA:
		    la a0, loja_caverna_sem_espada
		    j DESENHA_LOJA_FIM
		
		DESENHA_LOJA_COM_ESPADA:
		    la a0, loja_caverna
		
		DESENHA_LOJA_FIM:
		    li a1, 0
		    li a2, 0
		    mv a3, s0
		    xori a3, a3, 1
		    call PRINT

			
			
			j GAME_LOOP_LOJA
			
MOVE_LOJA:		li t1, 0xFF200000
			lw t0, 0(t1)
			andi t0, t0, 0x0001
			beq t0, zero, FIM
			lw t2, 4(t1)
			
			li t0, 'w'
			beq t2,t0,  UP
			
			li t0, 'a'
			beq t2,t0,  LEFT
			
			li t0, 'd'
			beq t2, t0, RIGHT
			
			li t0, 's'
			beq t2,t0,  DOWN
			li t0, 'e'
			beq t2,t0,  ATAQUE_LOJA
			j GAME_LOOP_LOJA
ATAQUE_LOJA:
    # se jÃ¡ pegou, volta
    la t0, PEGOU_ESPADA
    lw t1, 0(t0)
    bnez t1, VOLTA_LOJA

    # pega pos do jogador (POSI_BONECO Ã© .half)
    la t2, POSI_BONECO
    lh t3, 0(t2)    # playerX
    lh t4, 2(t2)    # playerY

    # pega pos da espada (.word)
    la t5, ESPADA_X
    lw t6, 0(t5)    # espadaX
    la t5, ESPADA_Y
    lw t0, 0(t5)    # espadaY

    # abs(playerX - espadaX)
    sub t1, t3, t6
    blt t1, zero, .fixX
    j .testaY
.fixX:
    sub t1, t6, t3

.testaY:
    li t2, 16
    bgt t1, t2, VOLTA_LOJA  # longe demais no X

    # abs(playerY - espadaY)
    sub t1, t4, t0
    blt t1, zero, .fixY
    j .perto
.fixY:
    sub t1, t0, t4

.perto:
    bgt t1, t2, VOLTA_LOJA  # longe demais no Y

    # estÃ¡ perto -> pega espada
    la t0, PEGOU_ESPADA
    li t1, 1
    sw t1, 0(t0)

    # dobra o dano (DANO_JOGADOR .word)
    la t0, DANO_JOGADOR
    lw t1, 0(t0)
    slli t1, t1, 1
    sw t1, 0(t0)
    
    # *** TOCA SOM DE ITEM ESPECIAL COLETADO ***
    call SOM_MOEDA

    # redesenha mapa sem espada (se quiser forÃ§ar a tela atual)
    la a0, loja_caverna_sem_espada
    li a1, 0
    li a2, 0
    li a3, 0
    call PRINT

VOLTA_LOJA:
    j GAME_LOOP_LOJA
	
			
LEFT: 			
			la t0, FASE_STATE
			lh t1, 0(t0)
			li t2, 1
			beq t1, t2, PORTA_PARA_INICIO
			li t2, 2
			beq t1, t2, PORTA_PARA_FASE_1
			j CONTINUA_LEFT
			
PORTA_PARA_INICIO:	la t0, INIMIGO_TIRO_VIVO
			lh t1, 0(t0)
			beqz t1, CONTINUA_LEFT
			
			la t0, POSI_BONECO
			
			lh t1, 2(t0)
			li t2, 100
			blt t1,t2, CONTINUA_LEFT
			li t2, 130
			bgt t1, t2, CONTINUA_LEFT
			lh t1, 0(t0)
			addi t1,t1, -20
			bgt t1, zero, CONTINUA_LEFT
			la t0, FASE_STATE
			
			sh zero, 0(t0)
			
			la t0, POSI_BONECO
			li t1, 300
			sh t1, 0(t0)
			j SETUP_FASE_0

PORTA_PARA_FASE_1:	
			la t0, INIMIGO_SEGUE_VIVO
			lh t1, 0(t0)
			beqz t1, CONTINUA_LEFT
			
			la t0, POSI_BONECO
			
			lh t1, 2(t0)
			li t2, 100
			blt t1,t2, CONTINUA_LEFT
			li t2, 130
			bgt t1, t2, CONTINUA_LEFT
			lh t1, 0(t0)
			addi t1,t1, -20
			bgt t1, zero, CONTINUA_LEFT
			la t0, FASE_STATE
			li t1, 1
			sh t1, 0(t0)
			la t0, POSI_BONECO
			li t1, 300
			sh t1, 0(t0)
			
			j SETUP_FASE_1		

CONTINUA_LEFT:		la t0, POSI_BONECO
	
			la t1, SAVE_POSI
			lw t2, 0(t0)
			sw t2, 0(t1)
			
			lh t1, 0(t0)
			addi t1, t1, -20
			bltz t1, FIM
			sh t1, 0(t0)
			ret

RIGHT: 			
			la t0, FASE_STATE
			li t2, 1
			lh t1, 0(t0)
			bne t1, t2, PORTA_FASE_1
			la t0,INIMIGO_TIRO_VIVO
			lh t1, 0(t0)
			beqz t1,CONTINUA
			
			la t0, POSI_BONECO
			lh t1, 2(t0)
			li t2, 100
			blt  t1, t2,CONTINUA
			li t2, 130
			bgt t1, t2, CONTINUA
			lh t1, 0(t0)
			addi t1,t1, 20
			li t2, 320
			blt t1, t2,CONTINUA
			la t0, FASE_STATE
			li t1, 2
			sh t1, 0(t0)
			la t0, POSI_BONECO
			li t1, 300
			sh zero, 0(t0)
			j SETUP_FASE_2

PORTA_FASE_1:		la t0, FASE_STATE
			lh t1, 0(t0)
			bnez t1, CONTINUA
			la t0, POSI_BONECO
			lh t1, 2(t0)
			li t2, 100
			blt  t1, t2,CONTINUA
			li t2, 130
			bgt t1, t2, CONTINUA
			lh t1, 0(t0)
			addi t1,t1, 20
			li t2, 320
			blt t1, t2,CONTINUA
			la t0, FASE_STATE
			li t1, 1
			sh t1, 0(t0)
			la t0, POSI_BONECO
			li t1, 0
			sh t1, 0(t0)
			j SETUP_FASE_1

CONTINUA:		la t0, POSI_BONECO
			la t1, SAVE_POSI
			lw t2, 0(t0)

			sw t2, 0(t1)
			
			lh t1, 0(t0)
			addi t1, t1, +20 #tamanho do boneco ate ele ficar total na tela
			li t2, 300
			bgt t1, t2, FIM
			sh t1, 0(t0)
			ret
		
UP: 			
			la t0, FASE_STATE
			lh t1, 0(t0)
			li t2, 5
			bne  t1,t2, CONTINUA_UP
			la t0, POSI_BONECO
			lh t1, 0(t0)
			li t2, 130
			blt t1, t2, CONTINUA_UP
			li t2, 170
			bgt t1, t2, CONTINUA_UP
			lh t1, 2(t0)
			addi t1, t1, -20
			li t2, 70
			bge t1,t2,CONTINUA_UP
			la t0, FASE_STATE
			li t2, 0
			sh t2, 0(t0)
			la t0, POSI_BONECO
			li t2, 220
			sh t2, 2(t0)
			j SETUP_FASE_0
			
CONTINUA_UP:		la t0, POSI_BONECO
			la t1, SAVE_POSI #salva a posiÃ§Ã£o atual
			lw t2, 0(t0)
			sw t2, 0(t1)
			
			lh t1, 2(t0)
			addi t1, t1, -20 #tamanho do boneco ate ele ficar total na tela
			bltz t1, FIM
			sh t1, 2(t0)
			ret
		
DOWN: 			
    la t0, FASE_STATE
    lh t1, 0(t0)
    bnez t1, CONTINUA_DOWN

    la t0, POSI_BONECO
    lh t1, 0(t0)
    li t2, 150
    blt t1, t2, CONTINUA_DOWN
    li t2, 170
    bgt t1, t2, CONTINUA_DOWN

    lh t1, 2(t0)
    addi t1, t1, +20
    li t2, 220
    ble  t1, t2, CONTINUA_DOWN

    # ---------------------------------------------------------
    # BLOQUEIO DA PORTA â€�? SÃ“ ENTRA SE PEGOU_BOLA FOR 1
    # ---------------------------------------------------------
    la t3, PEGOU_BOLA
    lh t4, 0(t3)
    beqz t4, CONTINUA_DOWN   # 0 = NÃƒO pegou â†’ porta fechada
    # ---------------------------------------------------------

    la t0, FASE_STATE
    li t2, 5
    sh t2, 0(t0)

    la t0, POSI_BONECO
    li t2, 70
    sh t2, 2(t0)
    j SETUP_LOJA

		

CONTINUA_DOWN:		la t0, POSI_BONECO
			la t1, SAVE_POSI #salva a posiÃ§Ã£o atual
			lw t2, 0(t0)
			sw t2, 0(t1)
			
			lh t1, 2(t0)
			addi t1, t1, +20 #tamanho do boneco ate ele ficar total na tela
			li t2, 220
			bgt t1, t2, FIM
			sh t1, 2(t0)
			ret	
ATAQUE_CAMPO:

    # Verifica se jÃ¡ pegou a bola
    la t0, PEGOU_BOLA
    lw t1, 0(t0)
    bnez t1, VOLTA_CAMPO      # jÃ¡ pegou â†’ nÃ£o faz nada

    # Carrega posiÃ§Ã£o do jogador
    la t2, POSI_BONECO
    lh t3, 0(t2)      # playerX
    lh t4, 2(t2)      # playerY

    # Carrega posiÃ§Ã£o da bola
    la t5, BOLA_X
    lw t0, 0(t5)      # bolaX â†’ t0
    la t5, BOLA_Y
    lw t1, 0(t5)      # bolaY â†’ t1

    ####################################
    # Verifica proximidade 16Ã—16        #
    ####################################

    # |playerX âˆ’ bolaX|
    sub t2, t3, t0
    blt t2, zero, FIX_DIFX
    j TESTA_DIFY	

#===================================== TELA DE VITÃRIA ===============================================
TELA_VITORIA:
		# *** TOCA SOM DE VITÓRIA ***
		call SOM_VITORIA
		
		# Aqui você pode criar uma imagem de vitória (victory.data)
		# Por enquanto, vamos usar a mesma estrutura do menu
		la a0,vitoria  # SUBSTITUA por victory.data quando criar a imagem
		li a1, 0
		li a2, 0
		li a3, 0
		call PRINT
		li a3, 1
		call PRINT
		
		call VERIFICA_RESET_VITORIA
		
VERIFICA_RESET_VITORIA:
		li t1, 0xFF200000
		lw t0, 0(t1)
		andi t0, t0, 0x0001
		beq t0, zero, VERIFICA_RESET_VITORIA
		lw t2, 4(t1)
	
		li t0, 10  # Pressione ENTER para reiniciar
		beq t2, t0, RESET_COMPLETO
		j VERIFICA_RESET_VITORIA

RESET_COMPLETO:
		# Reinicia TUDO do jogo
		call INIT_MUSICA
		
		li s9, 10
		li s7, 10
		li s8, 50
		li s5, 0
		li s3, 0
		li s4, 0
		li s2, 0
		
		# Reseta flags
		la t0, FASE_STATE
		sh zero, 0(t0)
		la t0, INIMIGO_TIRO_VIVO
		sh zero, 0(t0)
		la t0, INIMIGO_SEGUE_VIVO
		sh zero, 0(t0)
		la t0, VITORIA_FLAG
		sh zero, 0(t0)
		la t0, PEGOU_BOLA
		sw zero, 0(t0)
		la t0, PEGOU_ESPADA
		sw zero, 0(t0)
		
		# Reseta posições dos inimigos
		la t0, INIMIGO_TIRO
		sw zero, 0(t0)
		la t0, INIMIGO_SEGUE
		li t2, 160
		li t3, 120
		sh t2, 0(t0)
		sh t3, 2(t0)
		
		# Reseta posição do jogador
		la t0, POSI_BONECO
		sw zero, 0(t0)
		
		# Reseta dano do jogador
		la t0, DANO_JOGADOR
		li t1, 1
		sw t1, 0(t0)
		
		j MENU

#===================================== TELA DE GAME OVER ===============================================			
MORREU:			
			# *** TOCA SOM DE MORTE ***
			call SOM_MORTE
			
			la a0, game_over
			li a1, 0
			li a2, 0
			li a3, 0
			call PRINT
			li a3, 1
			call PRINT
			
			sh zero, 0(t0)
			call VERIFICA_RESET
			
VERIFICA_RESET:		li t1, 0xFF200000
			lw t0, 0(t1)
			andi t0, t0, 0x0001
			beq t0, zero, VERIFICA_RESET
			lw t2, 4(t1)
		
			li t0, 10
			beq t2,t0, RESET_FASE
			j VERIFICA_RESET
			
RESET_FASE:		
			# Reinicia a mÃºsica
			call INIT_MUSICA
			
			li s9, 10
			li s7, 10
			li s8, 50
			li s5, 0
			li s3, 0
			li s4, 0
			li s2, 0
			la t0, FASE_STATE
			sh zero, 0(t0)
			la t0, INIMIGO_TIRO_VIVO
			li t1, 0
			sh t1, 0(t0)
			la t0, INIMIGO_SEGUE_VIVO
			sh t1, 0(t0)
			la t0, INIMIGO_TIRO
			sw zero, 0(t0)
			la t0, INIMIGO_SEGUE
			li t2, 160
			li t3, 120
			sh t2, 0(t0)
			sh t3, 2(t0)
			
			sh zero, 0(t0)
			j SETUP_GERAL
CALCULA_DANO:
    la t0, PEGOU_ESPADA
    lw t1, 0(t0)

    li t2, -1        # dano normal
    beqz t1, FIM_DANO

    li t2, -2        # dano dobrado

FIM_DANO:
    jr ra



#======================================FUNÃ‡ÃƒO TOCA MUSICA=======================================================================

# Inicializa as variÃ¡veis da mÃºsica
INIT_MUSICA:
			la t0, indice_nota
			sw zero, 0(t0)		# indice_nota = 0
			
			la t0, ultimo_tempo
			sw zero, 0(t0)		# ultimo_tempo = 0
			
			la t0, duracao_atual
			sw zero, 0(t0)		# duracao_atual = 0
			
			ret

# FunÃ§Ã£o principal que toca a mÃºsica em background
# Deve ser chamada a cada iteraÃ§Ã£o do game loop
# Usa ecall 31 (MidiOut async) para tocar notas
TOCA_MUSICA:
			# Salva registradores na pilha
			addi sp, sp, -48
			sw ra, 0(sp)
			sw t0, 4(sp)
			sw t1, 8(sp)
			sw t2, 12(sp)
			sw t3, 16(sp)
			sw t4, 20(sp)
			sw t5, 24(sp)
			sw t6, 28(sp)
			sw a0, 32(sp)
			sw a1, 36(sp)
			sw a2, 40(sp)
			sw a3, 44(sp)

			# LÃª o tempo atual usando ecall 30 (Time)
			li a7, 30
			ecall
			mv t6, a0		# t6 = tempo atual (low bits)
			
			# Carrega ultimo_tempo
			la t1, ultimo_tempo
			lw t2, 0(t1)		# t2 = ultimo_tempo
			
			# Carrega duracao_atual
			la t3, duracao_atual
			lw t4, 0(t3)		# t4 = duracao_atual
			
			# Calcula tempo decorrido
			sub t5, t6, t2		# t5 = tempo_atual - ultimo_tempo
			
			# Verifica se jÃ¡ passou a duraÃ§Ã£o da nota atual
			blt t5, t4, FIM_TOCA_MUSICA	# Se ainda nÃ£o passou, retorna
			
			# Hora de tocar a prÃ³xima nota!
			# Atualiza ultimo_tempo
			la t1, ultimo_tempo
			sw t6, 0(t1)
			
			# Carrega Ã­ndice atual
			la t0, indice_nota
			lw t1, 0(t0)		# t1 = Ã­ndice atual
			
			# Carrega endereÃ§o da mÃºsica
			la t2, musica_tema
			
			# Calcula offset (Ã­ndice * 4 bytes por word)
			slli t3, t1, 2		# t3 = Ã­ndice * 4
			add t2, t2, t3		# t2 = endereÃ§o da nota atual
			
			# LÃª nota e duraÃ§Ã£o
			lw a0, 0(t2)		# a0 = nota MIDI (pitch)
			lw a1, 4(t2)		# a1 = duraÃ§Ã£o em ms
			
			# Verifica se chegou ao fim da mÃºsica (nota == -1)
			li t3, -1
			beq a0, t3, REINICIA_MUSICA
			
			# Configura parÃ¢metros para ecall 31 (MidiOut)
			# a0 = pitch (jÃ¡ estÃ¡ configurado)
			# a1 = duration (jÃ¡ estÃ¡ configurado)
			li a2, 0		# a2 = instrument (0 = Acoustic Grand Piano)
			li a3, 100		# a3 = volume (0-127)
			
			# Toca a nota usando ecall 31 (MidiOut - async)
			li a7, 31
			ecall
			
			# Atualiza duraÃ§Ã£o atual
			la t3, duracao_atual
			sw a1, 0(t3)
			
			# Incrementa Ã­ndice (avanÃ§a 2 posiÃ§Ãµes: nota + duraÃ§Ã£o)
			addi t1, t1, 2
			la t0, indice_nota
			sw t1, 0(t0)
			
			j FIM_TOCA_MUSICA

REINICIA_MUSICA:
			# Reinicia do comeÃ§o
			la t0, indice_nota
			sw zero, 0(t0)
			
			la t0, duracao_atual
			sw zero, 0(t0)
			
FIM_TOCA_MUSICA:
			# Restaura registradores
			lw ra, 0(sp)
			lw t0, 4(sp)
			lw t1, 8(sp)
			lw t2, 12(sp)
			lw t3, 16(sp)
			lw t4, 20(sp)
			lw t5, 24(sp)
			lw t6, 28(sp)
			lw a0, 32(sp)
			lw a1, 36(sp)
			lw a2, 40(sp)
			lw a3, 44(sp)
			addi sp, sp, 48
			ret
			
#===================================== FUNÇÃO SOM DE MOEDA/ITEM ================================================================================

# Função que toca o efeito sonoro de coletar moeda/item
# Não recebe parâmetros
# Salva e restaura registradores para não interferir no jogo
SOM_MOEDA:
	# Salva registradores na pilha
	addi sp, sp, -32
	sw ra, 0(sp)
	sw s0, 4(sp)
	sw s1, 8(sp)
	sw t0, 12(sp)
	sw a0, 16(sp)
	sw a1, 20(sp)
	sw a2, 24(sp)
	sw a3, 28(sp)
	
	# Carrega dados do som
	la s0, TAMANHO_SOM_MOEDA
	lw s1, 0(s0)          # s1 = número de notas
	la s0, NOTAS_MOEDA     # s0 = endereço das notas
	li t0, 0              # t0 = contador
	li a2, 88             # a2 = instrumento (88 = synth pad)
	li a3, 110            # a3 = volume alto
	
LOOP_SOM_MOEDA:
	beq t0, s1, FIM_SOM_MOEDA
	
	# Carrega nota e duração
	lw a0, 0(s0)          # a0 = nota MIDI
	lw a1, 4(s0)          # a1 = duração em ms
	
	# Toca a nota (ecall 31 - MidiOut async)
	li a7, 31
	ecall
	
	# Espera a duração da nota (ecall 32 - Sleep)
	mv a0, a1             # a0 = tempo de espera
	li a7, 32
	ecall
	
	# Próxima nota
	addi s0, s0, 8        # Avança 8 bytes (2 words)
	addi t0, t0, 1        # Incrementa contador
	j LOOP_SOM_MOEDA
	
FIM_SOM_MOEDA:
	# Restaura registradores
	lw ra, 0(sp)
	lw s0, 4(sp)
	lw s1, 8(sp)
	lw t0, 12(sp)
	lw a0, 16(sp)
	lw a1, 20(sp)
	lw a2, 24(sp)
	lw a3, 28(sp)
	addi sp, sp, 32
	ret

#===================================== FUNÇÃO SOM DE VITÓRIA ================================================================================

# Função que toca o efeito sonoro de vitória
# Não recebe parâmetros
SOM_VITORIA:
	# Salva registradores na pilha
	addi sp, sp, -32
	sw ra, 0(sp)
	sw s0, 4(sp)
	sw s1, 8(sp)
	sw t0, 12(sp)
	sw a0, 16(sp)
	sw a1, 20(sp)
	sw a2, 24(sp)
	sw a3, 28(sp)
	
	# Carrega dados do som
	la s0, TAMANHO_SOM_VITORIA
	lw s1, 0(s0)          # s1 = número de notas
	la s0, NOTAS_VITORIA   # s0 = endereço das notas
	li t0, 0              # t0 = contador
	li a2, 73             # a2 = instrumento (73 = flute)
	li a3, 127            # a3 = volume máximo
	
LOOP_SOM_VITORIA:
	beq t0, s1, FIM_SOM_VITORIA
	
	# Carrega nota e duração
	lw a0, 0(s0)          # a0 = nota MIDI
	lw a1, 4(s0)          # a1 = duração em ms
	
	# Toca a nota
	li a7, 31
	ecall
	
	# Espera a duração da nota
	mv a0, a1
	li a7, 32
	ecall
	
	# Próxima nota
	addi s0, s0, 8
	addi t0, t0, 1
	j LOOP_SOM_VITORIA
	
FIM_SOM_VITORIA:
	# Restaura registradores
	lw ra, 0(sp)
	lw s0, 4(sp)
	lw s1, 8(sp)
	lw t0, 12(sp)
	lw a0, 16(sp)
	lw a1, 20(sp)
	lw a2, 24(sp)
	lw a3, 28(sp)
	addi sp, sp, 32
	ret

#===================================== FUNÇÃO SOM DE MORTE/DANO ================================================================================

# Função que toca o efeito sonoro de morte ou dano
# Não recebe parâmetros
SOM_MORTE:
	# Salva registradores na pilha
	addi sp, sp, -32
	sw ra, 0(sp)
	sw s0, 4(sp)
	sw s1, 8(sp)
	sw t0, 12(sp)
	sw a0, 16(sp)
	sw a1, 20(sp)
	sw a2, 24(sp)
	sw a3, 28(sp)
	
	# Carrega dados do som
	la s0, TAMANHO_SOM_MORTE
	lw s1, 0(s0)          # s1 = número de notas
	la s0, NOTAS_MORTE     # s0 = endereço das notas
	li t0, 0              # t0 = contador
	li a2, 80             # a2 = instrumento (80 = square wave)
	li a3, 100            # a3 = volume médio
	
LOOP_SOM_MORTE:
	beq t0, s1, FIM_SOM_MORTE
	
	# Carrega nota e duração
	lw a0, 0(s0)          # a0 = nota MIDI
	lw a1, 4(s0)          # a1 = duração em ms
	
	# Toca a nota
	li a7, 31
	ecall
	
	# Espera a duração da nota
	mv a0, a1
	li a7, 32
	ecall
	
	# Próxima nota
	addi s0, s0, 8
	addi t0, t0, 1
	j LOOP_SOM_MORTE
	
FIM_SOM_MORTE:
	# Restaura registradores
	lw ra, 0(sp)
	lw s0, 4(sp)
	lw s1, 8(sp)
	lw t0, 12(sp)
	lw a0, 16(sp)
	lw a1, 20(sp)
	lw a2, 24(sp)
	lw a3, 28(sp)
	addi sp, sp, 32
	ret

#===================================== FUNÃ‡ÃƒO PRINT ================================================================================
	
#		a0= endereÃ§o da imagem que eu quero ler
#		a1=x
#		a2=y
#		a3 = qual frame(0 ou 1)
#===================================================
#		t0= endereÃ§o do bit map(qual frame e pixel)
#		t1= endereÃ§o da imagem(anda com o bitmap)
#		t2= contador de linhas
#		t3= contador de colunas
#		t4= largura da imagem
#		t5= altura da imagem
PRINT:			li t0, 0xFF0
			add t0, t0, a3
			slli t0, t0, 20
			
			add t0, t0, a1
			li t1, 320
			mul t1, t1, a2
			add t0, t0, t1
			
			addi t1, a0, 8
			
			mv t2, zero
			mv t3, zero
			
			lw t5,0(a0) #le a altura da imagem para t5
			lw t4, 4(a0) #le a largura da imagem para t4
			
			
PRINT_LINHA:		lw t6, 0(t1)
			sw t6, 0(t0)
			
			addi t0, t0, 4
			addi t1, t1, 4
			
			addi t3, t3, 4
			blt t3, t4,PRINT_LINHA
			
			addi t0, t0, 320
			sub t0, t0, t5
			
			mv t3, zero
			addi t2, t2 ,1
			
			ble t2, t5, PRINT_LINHA
			
			ret

.data
.include "imagens/estadiomapa1.1.data"
.include "imagens/inimigoremo.data"
.include "imagens/game_over.data"
.include "imagens/bala.data"
.include "imagens/menupsc.data"
.include "imagens/loja_caverna.data"
.include "imagens/personagem.2.data"
.include "imagens/rua.data"
.include "imagens/inimigo1.data"
.include "imagens/estadiomapa2.data"
.include "imagens/loja_caverna_sem_espada.data"
.include "imagens/estadiomapa1fechado.data"
.include "imagens/ataque_remo.data"
.include "imagens/vitoria.data"
