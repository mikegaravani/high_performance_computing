% Benchmark for recursively partitioning meshes, based on various
% bisection approaches
%
% D.P & O.S for the "HPC Course" at USI and
%                   "HPC Lab for CSE" at ETH Zurich



% add necessary paths
addpaths_GP;
nlevels_a = 3;
nlevels_b = 4;

fprintf('       *********************************************\n')
fprintf('       ***  Recursive graph bisection benchmark  ***\n');
fprintf('       *********************************************\n')

% load cases
cases = {
    'airfoil1.mat';
    'netz4504_dual.mat';
    'stufe.mat';
    '3elt.mat';
    'barth4.mat';
    'ukerbe1.mat';
    'crack.mat';
    };

nc = length(cases);
maxlen = 0;
for c = 1:nc
    if length(cases{c}) > maxlen
        maxlen = length(cases{c});
    end
end

for c = 1:nc
    fprintf('.');
    sparse_matrices(c) = load(cases{c});
end


fprintf('\n\n Report Cases         Nodes     Edges\n');
fprintf(repmat('-', 1, 40));
fprintf('\n');
for c = 1:nc
    spacers  = repmat('.', 1, maxlen+3-length(cases{c}));
    [params] = Initialize_case(sparse_matrices(c));
    fprintf('%s %s %10d %10d\n', cases{c}, spacers,params.numberOfVertices,params.numberOfEdges);
end

%% Create results table
fprintf('\n%7s %16s %20s %16s %16s\n','Bisection','Spectral','Metis 5.0.2','Coordinate','Inertial');
fprintf('%10s %10d %6d %10d %6d %10d %6d %10d %6d\n','Partitions',8,16,8,16,8,16,8,16);
fprintf(repmat('-', 1, 100));
fprintf('\n');


for c = 1:nc
    spacers = repmat('.', 1, maxlen+3-length(cases{c}));
    fprintf('%s %s', cases{c}, spacers);
    sparse_matrix = load(cases{c});
    

    % Recursively bisect the loaded graphs in 8 and 16 subgraphs.
    % Steps
    % 1. Initialize the problem
    [params] = Initialize_case(sparse_matrices(c));
    W      = params.Adj;
    coords = params.coords;
    
    % 2. Recursive routines

    % i. Spectral
    map_spectral_8 = rec_bisection( ...
        'bisection_spectral',nlevels_a,W,coords,0);

    map_spectral_16 = rec_bisection( ...
        'bisection_spectral',nlevels_b,W,coords,0);


    % ii. Metis
    map_metis_8 = rec_bisection( ...
        'bisection_metis',nlevels_a,W,coords,0);

    map_metis_16 = rec_bisection( ...
        'bisection_metis',nlevels_b,W,coords,0);


    % iii. Coordinate
    map_coord_8 = rec_bisection( ...
        'bisection_coordinate',nlevels_a,W,coords,0);

    map_coord_16 = rec_bisection( ...
        'bisection_coordinate',nlevels_b,W,coords,0);


    % iv. Inertial
    map_inertial_8 = rec_bisection( ...
        'bisection_inertial',nlevels_a,W,coords,0);

    map_inertial_16 = rec_bisection( ...
        'bisection_inertial',nlevels_b,W,coords,0);


    % 3. Calculate number of cut edges

    cut_spectral_8  = cutsize(W,map_spectral_8);
    cut_spectral_16 = cutsize(W,map_spectral_16);

    cut_metis_8  = cutsize(W,map_metis_8);
    cut_metis_16 = cutsize(W,map_metis_16);

    cut_coord_8  = cutsize(W,map_coord_8);
    cut_coord_16 = cutsize(W,map_coord_16);

    cut_inertial_8  = cutsize(W,map_inertial_8);
    cut_inertial_16 = cutsize(W,map_inertial_16);


    % Verify the number of partitions
    maps8 = {map_spectral_8, map_metis_8, ...
             map_coord_8, map_inertial_8};

    maps16 = {map_spectral_16, map_metis_16, ...
              map_coord_16, map_inertial_16};

    for k = 1:4
        assert(numel(unique(maps8{k})) == 8);
        assert(numel(unique(maps16{k})) == 16);

        assert(numel(maps8{k}) == size(W,1));
        assert(numel(maps16{k}) == size(W,1));
    end


    % Print results in the original table format
    fprintf('%6d %6d %10d %6d %10d %6d %10d %6d\n', ...
        cut_spectral_8, cut_spectral_16, ...
        cut_metis_8, cut_metis_16, ...
        cut_coord_8, cut_coord_16, ...
        cut_inertial_8, cut_inertial_16);


    % 4. Visualize the crack mesh for 16 partitions
    if strcmp(cases{c},'crack.mat')

        resultsDir = '../results';

        if ~exist(resultsDir,'dir')
            mkdir(resultsDir);
        end

        maps = {map_spectral_16, map_metis_16, ...
                map_coord_16, map_inertial_16};

        names = {'Spectral','METIS', ...
                 'Coordinate','Inertial'};

        for k = 1:4

            fig = figure('Visible','off');

            gplotmap(W,coords,maps{k});

            edgecut = cutsize(W,maps{k});

            title(sprintf('%s - 16 partitions - Cut: %d', ...
                names{k},edgecut));

            exportgraphics(fig, ...
                fullfile(resultsDir, ...
                ['crack_' names{k} '_16.png']), ...
                'Resolution',300);

            close(fig);

        end

    end

end
