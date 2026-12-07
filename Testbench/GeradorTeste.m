% gerador_entradas_TB.m
rng('shuffle'); 

PASTA = 'C:\Users\Public\arquivo\Bienvenido\Cinematica_Direta_Fanuc200i\Matlab';
if ~exist(PASTA, 'dir'), mkdir(PASTA); end

% 1. Carrega os 550 angulos reais
poses = single(load(fullfile(PASTA, 'theta_data.txt')));
NUM_POSES = size(poses, 1);

% 2. Gera 1 UNICO vetor de deltas (ex: -0.5 a 0.5)
delta = single(-0.5 + 1.0 * rand(1, 28));

% 3. Escreve apenas os bits no arquivo deltas.txt
fid_d = fopen(fullfile(PASTA, 'deltas.txt'), 'wt');
for i = 1:28
    fprintf(fid_d, '%s\n', float2bin32(delta(i))); 
end
fclose(fid_d);

% 4. Escreve apenas os bits no arquivo poses.txt
fid_p = fopen(fullfile(PASTA, 'poses.txt'), 'wt');
for p = 1:NUM_POSES
    for k = 1:6
        fprintf(fid_p, '%s ', float2bin32(poses(p,k))); 
    end
    fprintf(fid_p, '\n');
end
fclose(fid_p);

fprintf('Arquivos "deltas.txt" e "poses.txt" GERADOS com SUCESSO!\n');

% Função Auxiliar
function bStr = float2bin32(val)
    bStr = dec2bin(typecast(single(val), 'uint32'), 32);
end