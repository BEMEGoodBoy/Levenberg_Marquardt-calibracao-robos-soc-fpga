% compara_tb.m (Com Gráficos para Apresentação)
PASTA = 'C:\Users\Public\arquivo\Bienvenido\Cinematica_Direta_Fanuc200i\Matlab';

% 1. Le os Deltas
fid_d = fopen(fullfile(PASTA, 'deltas.txt'), 'rt');
deltas = zeros(1, 28, 'single');
for i = 1:28
    deltas(i) = bin32tofloat(fgetl(fid_d));
end
fclose(fid_d);

% 2. Le as Poses
fid_p = fopen(fullfile(PASTA, 'poses.txt'), 'rt');
poses = [];
while ~feof(fid_p)
    linha = strtrim(fgetl(fid_p)); 
    if isempty(linha), continue; end
    partes = strsplit(linha); 
    vals = zeros(1,6,'single');
    for k=1:6, vals(k) = bin32tofloat(partes{k}); end
    poses = [poses; vals];
end
fclose(fid_p);
num_poses = size(poses, 1);

% 3. Le a saida do Vivado
fid_v = fopen(fullfile(PASTA, 'saida_vivado.txt'), 'rt');
vhdl_xyz = zeros(num_poses, 3, 'single');
for i = 1:num_poses
    linha = strtrim(fgetl(fid_v)); 
    partes = strsplit(linha, ' ');
    vhdl_xyz(i,1) = bin32tofloat(partes{1}); 
    vhdl_xyz(i,2) = bin32tofloat(partes{2}); 
    vhdl_xyz(i,3) = bin32tofloat(partes{3});
end
fclose(fid_v);

% 4. Constantes estruturais (IEEE-754)
consts.P150 = single(150); consts.P250 = single(250); consts.P75  = single(75);
consts.M290 = single(-290); consts.M80  = single(-80);
consts.M90  = single(-90); consts.P90 = single(90); consts.P180 = single(180);
consts.A7_a = single(0.082479); consts.A7_b = single(-0.251255); consts.A7_d = single(142.757);

erros_mm = zeros(num_poses, 1);
matlab_xyz = zeros(num_poses, 3, 'single'); % Nova matriz para salvar o gabarito

% 5. Faz a comparacao pose por pose
for p = 1:num_poses
    th = poses(p,:); 
    d = deltas;
    
    A0 = transform_full(d(1),d(6),d(4),d(2),d(3),d(5));
    A1 = transform_std(th(1),0,consts.P150+d(7),consts.M90+d(8));
    A2 = transform_hayati(th(2)+d(9),consts.P250+d(10),consts.P180+d(11),d(12));
    A3 = transform_std(th(3)+d(13),d(14),consts.P75+d(15),consts.M90+d(16));
    A4 = transform_std(th(4)+d(17),consts.M290+d(18),d(19),consts.P90+d(20));
    A5 = transform_std(th(5)+d(21),d(22),d(23),consts.M90+d(24));
    A6 = transform_std(th(6),consts.M80+d(25),d(26),consts.P180+d(27));
    A7 = transform_full(consts.M90,consts.A7_d,consts.A7_a,0,0,consts.A7_b);
    A8 = transform_full(0,d(28),0,0,0,0);
    
    T_matlab = A0 * A1 * A2 * A3 * A4 * A5 * A6 * A7 * A8;
    
    xyz_matlab = single([T_matlab(1,4), T_matlab(2,4), T_matlab(3,4)]);
    matlab_xyz(p,:) = xyz_matlab; % Salva para o grafico 3D
    
    xyz_vhd = vhdl_xyz(p,:);
    erros_mm(p) = norm(xyz_matlab - xyz_vhd);
end

% 6. Exibe os resultados
rmse_final = sqrt(mean(erros_mm.^2));
fprintf('\n===================================================\n');
fprintf('       VALIDAÇÃO 32-BITS (550 POSES LOTE)        \n');
fprintf('===================================================\n');
fprintf('Maior erro encontrado em uma pose: %.6f mm\n', max(erros_mm));
fprintf('RMSE Global (Distância Média 3D) : %.6f mm\n', rmse_final);
fprintf('===================================================\n');

% =========================================================================
% GERADOR DE GRÁFICOS PARA APRESENTAÇÃO
% =========================================================================
set(0, 'DefaultAxesFontSize', 12, 'DefaultLineLineWidth', 1.5);

% GRÁFICO 1: Sobreposição 3D (Workspace)
fig1 = figure('Name', 'Comparação do Espaço 3D', 'Position', [100, 100, 800, 600]);
plot3(matlab_xyz(:,1), matlab_xyz(:,2), matlab_xyz(:,3), 'b.', 'MarkerSize', 15, 'DisplayName', 'Referência (MATLAB)');
hold on;
plot3(vhdl_xyz(:,1), vhdl_xyz(:,2), vhdl_xyz(:,3), 'ro', 'MarkerSize', 5, 'LineWidth', 1, 'DisplayName', 'IP Core (FPGA)');
grid on;
title('Comparação da Nuvem de Pontos (Cinemática Direta)');
xlabel('Eixo X (mm)'); ylabel('Eixo Y (mm)'); zlabel('Eixo Z (mm)');
legend('Location', 'best');
view(3); % Visão 3D padrão

% GRÁFICO 2: Erro Absoluto ao Longo das Poses
fig2 = figure('Name', 'Erro por Pose', 'Position', [150, 150, 900, 400]);
plot(1:num_poses, erros_mm, 'Color', [0.2 0.2 0.2], 'DisplayName', 'Erro Euclidiano');
hold on;
yline(rmse_final, 'r--', ['RMSE: ', num2str(rmse_final, '%.3f'), ' mm'], ...
    'LineWidth', 2, 'LabelHorizontalAlignment', 'left', 'DisplayName', 'RMSE Global');
yline(max(erros_mm), 'b:', ['Máximo: ', num2str(max(erros_mm), '%.3f'), ' mm'], ...
    'LineWidth', 2, 'LabelHorizontalAlignment', 'left', 'DisplayName', 'Erro Máximo');
grid on;
title('Erro de Posicionamento Espacial (FPGA vs Referência)');
xlabel('Índice da Pose (1 a 550)');
ylabel('Erro Absoluto Euclidiano (mm)');
xlim([1 num_poses]);
legend('Location', 'northeast');

% GRÁFICO 3: Histograma de Distribuição do Erro
fig3 = figure('Name', 'Distribuição do Erro', 'Position', [200, 200, 700, 500]);
histogram(erros_mm, 40, 'FaceColor', '#0072BD', 'EdgeColor', 'white');
grid on;
title('Distribuição Estatística do Erro de Truncamento');
xlabel('Erro Euclidiano (mm)');
ylabel('Frequência (Quantidade de Poses)');
xline(rmse_final, 'r--', 'LineWidth', 2, 'DisplayName', 'RMSE Global');
legend('Ocorrências', 'RMSE Global');

% ================= FUNÇÕES AUXILIARES =================

function f = bin32tofloat(binStr)
    binStr = strtrim(binStr);
    if length(binStr) < 32, f = single(0); return; end
    f = typecast(uint32(bin2dec(binStr)), 'single');
end

function T = transform_std(th,d,a,alfa)
    r = single(pi/180); th=th*r; alfa=alfa*r;
    cT=cos(th); sT=sin(th); cA=cos(alfa); sA=sin(alfa);
    T = [ cT -sT*cA sT*sA a*cT; sT cT*cA -cT*sA a*sT; 0 sA cA d; 0 0 0 1];
end
function T = transform_hayati(th,a,alfa,beta)
    r = single(pi/180); th=th*r; alfa=alfa*r; beta=beta*r;
    cT=cos(th);sT=sin(th);cA=cos(alfa);sA=sin(alfa);cB=cos(beta);sB=sin(beta);
    T = [cT*cB-sT*sA*sB -sT*cA cT*sB+sT*sA*cB a*cT; sT*cB+cT*sA*sB cT*cA sT*sB-cT*sA*cB a*sT; -cA*sB sA cA*cB 0; 0 0 0 1];
end
function T = transform_full(th,d,a,alfa,beta,b)
    r = single(pi/180); th=th*r; alfa=alfa*r; beta=beta*r;
    cT=cos(th);sT=sin(th);cA=cos(alfa);sA=sin(alfa);cB=cos(beta);sB=sin(beta);
    T = [cT*cB cT*sB*sA-sT*cA cT*sB*cA+sT*sA a; sT*cB sT*sB*sA+cT*cA sT*sB*cA-cT*sA b; -sB cB*sA cB*cA d; 0 0 0 1];
end