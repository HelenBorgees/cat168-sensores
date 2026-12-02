# CAT168 - Sensores virtuais

Códigos do trabalho de Interfaceamento de Sistemas da UFOP. Usei MATLAB R2026b com o Deep Learning Toolbox.

As três planilhas usadas no trabalho estão incluídas na pasta dados: ball_pt.xlsx, dadosTrafos.xlsx e carga_eletrica.xlsx. O arquivo oleo_teste.csv traz as dez amostras da questão 6.

Abra a pasta do projeto no MATLAB e execute:

```matlab
addpath(genpath('matlab'))
inspecionar
q05
q06
q07
```

A questão 5 estima a posição a partir das duas tensões. A 6 compara dois treinamentos para classificar as amostras de óleo. A 7 prevê a carga elétrica até 24 horas à frente. Os gráficos e as tabelas são gravados em figuras e resultados.
