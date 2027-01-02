# Plant & Hunt · Windows x64 · 0.5.5

[Baixar o jogo completo](https://github.com/marmitero/plant-and-hunt/archive/refs/heads/windows-0.5.5.zip) · [Primeiros passos](LEIA-ME.txt) · [Guia da caverna](Guia-Lume.txt)

Extraia o ZIP inteiro em uma pasta nova com permissão de escrita. No Windows 10 ou 11, conecte os controles e abra **jogar.bat**. Na primeira execução, o atalho reúne os dois volumes de dados e extrai o motor localmente. Mantenha as pastas `motor` e `dados` ao lado do atalho. O jogo funciona offline.

Na superfície, **E / A** interage. Abra o guia das ferramentas com **H / R3**. Escolha com **1–8** ou **LB/RB** e use com **F / X**. O clique esquerdo também trabalha numa casa vizinha.

A ferramenta age no instante do contato. Mudar a seleção durante o gesto deixa a nova ferramenta pronta para a ação seguinte.

Para consultar a previsão, abra o **Caderno** com **Tab / Y** e escolha **Gazeta**. Garoa, chuva, temporal e neve regam os cultivos. Para desligar os clarões dos temporais, desative **Efeitos de tela** nas opções.

Se a preparação automática falhar, abra o Prompt de Comando na pasta deste arquivo e execute os comandos abaixo para montar a mesma versão.

```bat
copy /b motor\motor.001+motor\motor.002+motor\motor.003+motor\motor.004 motor.zip
tar.exe -xf motor.zip Lume.exe
ren Lume.exe Plant-and-Hunt.exe
copy /b dados\porto.001+dados\porto.002 Plant-and-Hunt.pck
jogar.bat
```

Licenças do [Godot](Godot.txt), das [bibliotecas](Godot-Bibliotecas.txt) e da [fonte](Fonte.txt).
