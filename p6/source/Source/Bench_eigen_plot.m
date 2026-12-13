% Visualize information from the eigenspectrum of the graph Laplacian
%
% D.P & O.S for the "HPC Course" at USI and
%                   "HPC Lab for CSE" at ETH Zurich

% add necessary paths
addpaths_GP;

rng(1);

% Directory for results
resultsDir = '../results';

if ~exist(resultsDir,'dir')
    mkdir(resultsDir);
end

% Cases under consideration
meshes = {
    'airfoil1'
    'mesh3e1'
    'barth4'
    '3elt'
    'crack'
};

% Process all required graphs
for k = 1:numel(meshes)

    mesh = meshes{k};

    fprintf('\nProcessing %s\n',mesh);

    % Initialize the case
    data = load([mesh '.mat']);

    W = data.Problem.A;
    coords = data.Problem.aux.coord;

    n = size(W,1);

    % Ensure sparse, unweighted adjacency matrix
    W = spones(sparse(W));

    % Remove self-loops
    W = W - spdiags(diag(W),0,n,n);

    assert(issymmetric(W));
    assert(size(coords,1) == n);

    % 1. Construct the graph Laplacian
    D = spdiags(sum(W,2),0,n,n);
    L = D - W;

    % 2. Compute the three smallest eigenpairs
    opts.tol = 1e-10;
    opts.maxit = 1000;

    [V,E,flag] = eigs(L,3,-1e-6,opts);

    if flag ~= 0
        error('Eigenvalue calculation did not converge');
    end

    % Sort eigenvalues and corresponding eigenvectors
    [lambda,idx] = sort(diag(E),'ascend');
    V = V(:,idx);

    v1 = V(:,1);
    v2 = V(:,2);
    v3 = V(:,3);

    % Make the first eigenvector positive
    if mean(v1) < 0
        v1 = -v1;
    end

    % Validate eigenpairs
    residual = norm(L*V - V*diag(lambda),'fro');

    fprintf('Vertices: %d\n',n);
    fprintf('lambda1 = %.12e\n',lambda(1));
    fprintf('lambda2 = %.12e\n',lambda(2));
    fprintf('lambda3 = %.12e\n',lambda(3));
    fprintf('Eigenpair residual: %.3e\n',residual);

    assert(abs(lambda(1)) < 1e-8);
    assert(residual < 1e-7);

    % 3. Perform spectral bisection using the Fiedler vector
    [p1,p2] = partition(v2,1);

    assert(abs(numel(p1)-numel(p2)) <= 1);

    assert(isequal(sort([p1(:);p2(:)]),(1:n)'));

    edgecut = cutsize(W,p1);

    fprintf('Partition sizes: %d and %d\n', ...
        numel(p1),numel(p2));

    fprintf('Spectral edge cut: %d\n',edgecut);


    % -----------------------------------------------------
    % Exercise 2.6.1:
    % Plot first and second eigenvectors for airfoil1
    % -----------------------------------------------------

    if strcmp(mesh,'airfoil1')

        fig = figure('Visible','off', ...
            'Color','w', ...
            'Position',[100 100 1000 700]);

        subplot(2,1,1);

        plot(1:n,v1,'.','MarkerSize',4);

        xlabel('Vertex index');
        ylabel('v_1');

        title(sprintf( ...
            'airfoil1: First eigenvector (lambda_1 = %.3e)', ...
            lambda(1)));

        grid on;
        xlim([1 n]);

        % Show meaningful scale for constant eigenvector
        ylim([0 1.2/sqrt(n)]);

        subplot(2,1,2);

        plot(1:n,v2,'.','MarkerSize',4);

        xlabel('Vertex index');
        ylabel('v_2');

        title(sprintf( ...
            'airfoil1: Fiedler vector (lambda_2 = %.3e)', ...
            lambda(2)));

        grid on;
        xlim([1 n]);

        exportgraphics(fig, ...
            fullfile(resultsDir, ...
            'airfoil1_eigenvectors.png'), ...
            'Resolution',300);

        close(fig);

        fprintf('Mean of v1: %.8f\n',mean(v1));
        fprintf('Standard deviation of v1: %.3e\n',std(v1));
        fprintf('Expected constant: %.8f\n',1/sqrt(n));

        fprintf('Saved airfoil1_eigenvectors.png\n');

    else

        % -------------------------------------------------
        % Exercise 2.6.2:
        % Spatial projection of the Fiedler vector
        % -------------------------------------------------

        fig = figure('Visible','off', ...
            'Color','w', ...
            'Position',[100 100 1100 800]);

        ax = axes(fig);

        hold(ax,'on');

        % Original partitioned mesh at z = 0
        base_coords = [coords,zeros(n,1)];

        draw_partition(ax,W,base_coords,p1);

        % Project the Fiedler vector onto spatial coordinates
        scatter3(ax,coords(:,1),coords(:,2),v2, ...
            8,v2,'filled');

        xlabel(ax,'x');
        ylabel(ax,'y');
        zlabel(ax,'v_2');

        title(ax,sprintf( ...
            '%s: Spatial projection of the Fiedler vector', ...
            mesh));

        colormap(ax,jet(256));

        cb = colorbar(ax);
        cb.Label.String = 'Fiedler vector value';

        view(ax,45,25);

        axis(ax,'tight');

        grid(ax,'on');
        box(ax,'on');

        hold(ax,'off');

        exportgraphics(fig, ...
            fullfile(resultsDir, ...
            [mesh '_fiedler_projection.png']), ...
            'Resolution',300);

        close(fig);

        fprintf('Saved %s_fiedler_projection.png\n',mesh);


        % -------------------------------------------------
        % Exercise 2.6.3:
        % Graph drawing using spectral coordinates
        % -------------------------------------------------

        spectral_coords = [v2,v3];

        fig = figure('Visible','off', ...
            'Color','w', ...
            'Position',[100 100 1500 550]);

        % Original spatial partitioning
        ax1 = subplot(1,3,1);

        draw_partition(ax1,W,coords,p1);

        axis(ax1,'equal');
        axis(ax1,'tight');

        xlabel(ax1,'x');
        ylabel(ax1,'y');

        title(ax1,'Spatial bipartition');


        % Graph drawing in spectral coordinates
        ax2 = subplot(1,3,2);

        [i,j] = find(triu(W,1));

        draw_edges(ax2,spectral_coords,i,j,[0.2 0.2 0.2]);

        axis(ax2,'equal');
        axis(ax2,'tight');

        xlabel(ax2,'v_2');
        ylabel(ax2,'v_3');

        title(ax2,'Spectral graph drawing');


        % Bipartition in spectral coordinates
        ax3 = subplot(1,3,3);

        draw_partition(ax3,W,spectral_coords,p1);

        axis(ax3,'equal');
        axis(ax3,'tight');

        xlabel(ax3,'v_2');
        ylabel(ax3,'v_3');

        title(ax3,'Spectral bipartition');

        sgtitle(sprintf('%s - Spectral edge cut: %d', ...
            mesh,edgecut));

        exportgraphics(fig, ...
            fullfile(resultsDir, ...
            [mesh '_spectral_drawing.png']), ...
            'Resolution',300);

        close(fig);

        fprintf('Saved %s_spectral_drawing.png\n',mesh);

    end

    % Save numerical results for later use
    save(fullfile(resultsDir,[mesh '_eigenvectors.mat']), ...
        'lambda','v1','v2','v3','p1','p2','edgecut');

end

fprintf('\nEigenvector benchmark completed successfully.\n');


% =========================================================
% Local plotting functions
% =========================================================

function draw_partition(ax,W,xy,part1)

    n = size(W,1);

    % Logical partition membership
    membership = false(n,1);
    membership(part1) = true;

    % Extract every undirected edge once
    [i,j] = find(triu(W,1));

    % Classify the edges
    inside1 = membership(i) & membership(j);
    inside2 = ~membership(i) & ~membership(j);
    crossing = membership(i) ~= membership(j);

    hold(ax,'on');

    % Edges inside partition 1: black
    draw_edges(ax,xy, ...
        i(inside1),j(inside1),[0 0 0]);

    % Edges inside partition 2: gray
    draw_edges(ax,xy, ...
        i(inside2),j(inside2),[0.65 0.65 0.65]);

    % Cut edges: red
    draw_edges(ax,xy, ...
        i(crossing),j(crossing),[0.9 0 0]);

    hold(ax,'off');

end


function draw_edges(ax,xy,i,j,color)

    if isempty(i)
        return;
    end

    % NaN-separated line segments
    X = [xy(i,1),xy(j,1),nan(numel(i),1)]';
    Y = [xy(i,2),xy(j,2),nan(numel(i),1)]';

    if size(xy,2) == 2

        plot(ax,X(:),Y(:), ...
            'Color',color,'LineWidth',0.35);

    else

        Z = [xy(i,3),xy(j,3),nan(numel(i),1)]';

        plot3(ax,X(:),Y(:),Z(:), ...
            'Color',color,'LineWidth',0.35);

    end

end

