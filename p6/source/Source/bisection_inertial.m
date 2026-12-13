%
% D.P & O.S for the "HPC Course" at USI and
%                   "HPC Lab for CSE" at ETH Zurich

function [part1,part2] = bisection_inertial(A,xy,picture)
% bisection_inertial : Inertial partition of a graph.
%
% [p1,p2] = bisection_inertial(A,xy) returns a list of the vertices on one side of a partition
%     obtained by bisection with a line or plane normal to a moment of inertia
%     of the vertices, considered as points in Euclidean space.
%     Input A is the adjacency matrix of the mesh (used only for the picture!);
%     each row of xy is the coordinates of a point in d-space.
%
% bisection_inertial(A,xy,1) also draws a picture.


% disp(' ');
% disp(' HPC Lab at USI:   ');
% disp(' Implement inertial bisection');
% disp(' ');

    % Step 1: Calculate the center of mass
    center = mean(xy,1);

    % Center the coordinates
    X = xy - center;

    % Step 2: Construct the inertia matrix
    Sxx = sum(X(:,1).^2);
    Syy = sum(X(:,2).^2);
    Sxy = sum(X(:,1).*X(:,2));

    M = [ Syy, -Sxy;
         -Sxy,  Sxx ];

    % Step 3: Calculate the eigenvectors of M
    [V,E] = eig(M);

    % Find the smallest eigenvalue
    [~,idx] = min(diag(E));

    % Corresponding eigenvector
    u = V(:,idx);

    % Step 4 and 5: Partition using the principal direction
    [part1,part2] = partition(X,u);

    % Visualize the partition if requested
    if picture == 1
        gplotpart(A,xy,part1);
        title('Inertial bisection');
    end

end


% <<<< Dummy implementation to generate a partitioning
% n   = size(A,1);
% map = zeros(n,1);
% map(1:round((n/2)))     = 0; 
% map((round((n/2))+1):n) = 1;


% [part1,part2] = other(map);

% if picture == 1
%     gplotpart(A,xy,part1);
%     title('Inertial bisection (dummy) using the Fiedler Eigenvector');
% end

% Dummy implementation to generate a partitioning >>>>
