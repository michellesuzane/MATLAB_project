classdef app1_exportedfinal < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure                 matlab.ui.Figure
        Building_z               matlab.ui.control.NumericEditField
        Z_BuildingLabel          matlab.ui.control.Label
        Building_Depth           matlab.ui.control.NumericEditField
        B_DepthLabel             matlab.ui.control.Label
        Width                    matlab.ui.control.NumericEditField
        WidthWLabel              matlab.ui.control.Label
        OutputValuesLabel        matlab.ui.control.Label
        InputValuesLabel         matlab.ui.control.Label
        BuildingDataLabel        matlab.ui.control.Label
        ZEditField               matlab.ui.control.NumericEditField
        Launchz_ALabel           matlab.ui.control.Label
        Label                    matlab.ui.control.Label
        LAUNCHCOORDINATESALabel  matlab.ui.control.Label
        TOFOutput                matlab.ui.control.Label
        MaxHeightOutput          matlab.ui.control.Label
        CalculateButton          matlab.ui.control.Button
        TimeOfFlight             matlab.ui.control.NumericEditField
        Time_of_FlightLabel      matlab.ui.control.Label
        MaxHeight                matlab.ui.control.NumericEditField
        Max_HeightLabel          matlab.ui.control.Label
        Angle                    matlab.ui.control.NumericEditField
        AngleLabel               matlab.ui.control.Label
        InitialVelocity          matlab.ui.control.NumericEditField
        Initial_VelocityLabel    matlab.ui.control.Label
        ButtonExt                matlab.ui.control.Button
        ButtonGUI                matlab.ui.control.Button
        ALabel                   matlab.ui.control.Label
        VLabel                   matlab.ui.control.Label
        HEditField               matlab.ui.control.NumericEditField
        BuildingHLabel           matlab.ui.control.Label
        DEditField               matlab.ui.control.NumericEditField
        DEditFieldLabel          matlab.ui.control.Label
        DistanceDLabel           matlab.ui.control.Label
        YEditField               matlab.ui.control.NumericEditField
        Launchy_ALabel           matlab.ui.control.Label
        XEditField               matlab.ui.control.NumericEditField
        Launchx_ALabel           matlab.ui.control.Label
        UIAxes                   matlab.ui.control.UIAxes
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Button pushed function: ButtonGUI
        function ButtonPushedFcn(app, event)
            runSimulation(app, false)
        end

        function runSimulation(app, openExternal)
            xA = app.XEditField.Value;
            yA = app.YEditField.Value;
            zA = app.ZEditField.Value;
            D  = app.DEditField.Value;
            H  = app.HEditField.Value;
            W  = app.Width.Value;
            BD = app.Building_Depth.Value;
            BZ = app.Building_z.Value;

            if W <= 0, W = 5; end
            if BD <= 0, BD = 5; end

            g = 9.81;
            x_building = xA + D;
            xB = x_building + 10;
            yB = yA;          % Depth (Y) stays aligned with launch/building
            zB = 5;           % Target landing height (Z)
            deltaX = xB - xA;
            deltaZ = zB - zA;

            angles = linspace(5, 85, 500);
            v_found = 0;
            a_found = 0;
            margin = 0.5;

                for i = 1:length(angles)
                theta = angles(i);
                rad = deg2rad(theta);
                v_sq = (g * deltaX^2) / (2 * (deltaX * tan(rad) - deltaZ) * cos(rad)^2);
                if v_sq > 0
                    v_test = sqrt(v_sq);
                    % Check height at BOTH front edge (D) and back edge (D + BD)
                    z_front = zA + D * tan(rad) - (g * D^2) / (2 * v_test^2 * cos(rad)^2);
                    z_back  = zA + (D + BD) * tan(rad) - (g * (D + BD)^2) / (2 * v_test^2 * cos(rad)^2);
                    
                    if z_front > (BZ + H + margin) && z_back > (BZ + H + margin)
                        v_found = v_test;
                        a_found = theta;
                        break;
                    end
                end
            end


            app.VLabel.Text = ['Required Velocity V: ', num2str(v_found, '%.2f'), ' m/s'];
            app.ALabel.Text = ['Required Angle a: ', num2str(a_found, '%.2f'), ' degrees'];

            t_total = deltaX / (v_found * cos(deg2rad(a_found)));
            t = linspace(0, t_total, 100);
            x = xA + (v_found * cos(deg2rad(a_found))) * t;
            y = linspace(yA, yB, 100);
            z = zA + (v_found * sin(deg2rad(a_found))) * t - 0.5 * g * t.^2;

            % 3D Building Box vertices and faces (X = distance, Y = width, Z = height)
            verts = [
                x_building,    yA - W/2, BZ;
                x_building+BD, yA - W/2, BZ;
                x_building+BD, yA + W/2, BZ;
                x_building,    yA + W/2, BZ;
                x_building,    yA - W/2, BZ + H;
                x_building+BD, yA - W/2, BZ + H;
                x_building+BD, yA + W/2, BZ + H;
                x_building,    yA + W/2, BZ + H
            ];
            faces = [1 2 3 4; 5 6 7 8; 1 2 6 5; 4 3 7 8; 1 4 8 5; 2 3 7 6];

            if openExternal
                fig = figure;
                ax = axes(fig);
                plot3(ax, x, y, z, 'b', 'LineWidth', 2);
                grid(ax, 'on');
                hold(ax, 'on');
                patch(ax, 'Vertices', verts, 'Faces', faces, 'FaceColor', 'r', 'FaceAlpha', 0.7);
                view(ax, 3);
                rotate3d(ax, 'on');
                xlabel(ax, 'Horizontal Position (X)');
                ylabel(ax, 'Depth / Width (Y)');
                zlabel(ax, 'Vertical Height (Z)');
                title(ax, '3D Trajectory Path (External Window)');
                hold(ax, 'off');
            else
                cla(app.UIAxes);
                plot3(app.UIAxes, x, y, z, 'b', 'LineWidth', 2);
                grid(app.UIAxes, 'on');
                hold(app.UIAxes, 'on');
                patch(app.UIAxes, 'Vertices', verts, 'Faces', faces, 'FaceColor', 'r', 'FaceAlpha', 0.7);
                view(app.UIAxes, 3);
                rotate3d(app.UIAxes, 'on');
                xlabel(app.UIAxes, 'Horizontal Position (X)');
                ylabel(app.UIAxes, 'Depth / Width (Y)');
                zlabel(app.UIAxes, 'Vertical Height (Z)');
                title(app.UIAxes, '3D Trajectory Path (Within GUI)');
                hold(app.UIAxes, 'off');
            end
        end

        % Button pushed function: ButtonExt
        function ButtonExtPushed(app, event)
            runSimulation(app, true)
        end

        % Button pushed function: CalculateButton
        function CalculateButtonPushed(app, event)
            v0 = app.InitialVelocity.Value;
            angleDeg = app.Angle.Value;
            H  = app.HEditField.Value;
            xA = app.XEditField.Value;
            yA = app.YEditField.Value;
            z0 = app.ZEditField.Value;          % Launch z_A (initial height)
            x_building = xA + app.DEditField.Value;
            W  = app.Width.Value;
            BD = app.Building_Depth.Value;
            BZ = app.Building_z.Value;

            if W <= 0, W = 5; end
            if BD <= 0, BD = 5; end
           
            % Physics Calculations
            g = 9.81;
            theta = deg2rad(angleDeg);
            vz = v0 * sin(theta);

            t_total = (vz + sqrt(vz^2 + 2 * g * z0)) / g;
            hMax = z0 + (vz^2) / (2 * g);

            % Update Numeric Edit Fields and Labels
            app.TimeOfFlight.Value = t_total;
            app.MaxHeight.Value = hMax;
            app.MaxHeightOutput.Text = ['Max Height: ', num2str(hMax, '%.2f'), ' m'];
            app.TOFOutput.Text = ['Time Of Flight: ', num2str(t_total, '%.2f'), ' s'];

            % Trajectory data in 3D
            t = linspace(0, t_total, 100);
            x = xA + (v0 * cos(theta)) * t;
            y = ones(size(t)) * yA;
            z = z0 + (vz * t) - (0.5 * g * t.^2);

            % Collision Detection
            D = app.DEditField.Value;
            z_at_building = z0 + D * tan(theta) - (g * D^2) / (2 * v0^2 * cos(theta)^2);

            if z_at_building <= (BZ + H)
                uialert(app.UIFigure, 'Collision detected! Increase velocity or angle.', 'Invalid Trajectory');
            else
                verts = [
                    x_building,    yA - W/2, BZ;
                    x_building+BD, yA - W/2, BZ;
                    x_building+BD, yA + W/2, BZ;
                    x_building,    yA + W/2, BZ;
                    x_building,    yA - W/2, BZ + H;
                    x_building+BD, yA - W/2, BZ + H;
                    x_building+BD, yA + W/2, BZ + H;
                    x_building,    yA + W/2, BZ + H
                ];
                faces = [1 2 3 4; 5 6 7 8; 1 2 6 5; 4 3 7 8; 1 4 8 5; 2 3 7 6];

                cla(app.UIAxes);
                plot3(app.UIAxes, x, y, z, 'b', 'LineWidth', 2);
                grid(app.UIAxes, 'on');
                hold(app.UIAxes, 'on');
                patch(app.UIAxes, 'Vertices', verts, 'Faces', faces, 'FaceColor', 'r', 'FaceAlpha', 0.7);
                view(app.UIAxes, 3);
                rotate3d(app.UIAxes, 'on');
                xlabel(app.UIAxes, 'Horizontal Position (X)');
                ylabel(app.UIAxes, 'Depth / Width (Y)');
                zlabel(app.UIAxes, 'Vertical Height (Z)');
                title(app.UIAxes, '3D Trajectory Path');
                hold(app.UIAxes, 'off');
            end
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 1040 554];
            app.UIFigure.Name = 'MATLAB App';

% Create UIAxes
app.UIAxes = uiaxes(app.UIFigure);
title(app.UIAxes, 'Title')
xlabel(app.UIAxes, 'X')
ylabel(app.UIAxes, 'Y')
zlabel(app.UIAxes, 'Z')
app.UIAxes.Position = [236 93 530 330];
% Create Launchx_ALabel
app.Launchx_ALabel = uilabel(app.UIFigure);
app.Launchx_ALabel.Position = [30 443 80 22];
app.Launchx_ALabel.Text = 'Launch x_A';
% Create XEditField
app.XEditField = uieditfield(app.UIFigure, 'numeric');
app.XEditField.Position = [116 443 70 22];
% Create Launchy_ALabel
app.Launchy_ALabel = uilabel(app.UIFigure);
app.Launchy_ALabel.Position = [30 408 80 22];
app.Launchy_ALabel.Text = 'Launch y_A';
% Create YEditField
app.YEditField = uieditfield(app.UIFigure, 'numeric');
app.YEditField.Position = [116 408 70 22];
% Create DistanceDLabel
app.DistanceDLabel = uilabel(app.UIFigure);
app.DistanceDLabel.Position = [30 245 80 22];
app.DistanceDLabel.Text = 'Distance D';
% Create DEditFieldLabel
app.DEditFieldLabel = uilabel(app.UIFigure);
app.DEditFieldLabel.HorizontalAlignment = 'right';
app.DEditFieldLabel.Position = [43 170 25 22];
app.DEditFieldLabel.Text = '';
% Create DEditField
app.DEditField = uieditfield(app.UIFigure, 'numeric');
app.DEditField.Position = [116 245 72 22];
app.DEditField.Value = 20;
% Create BuildingHLabel
app.BuildingHLabel = uilabel(app.UIFigure);
app.BuildingHLabel.Position = [30 280 80 22];
app.BuildingHLabel.Text = 'Building H';
% Create HEditField
app.HEditField = uieditfield(app.UIFigure, 'numeric');
app.HEditField.Position = [116 280 70 22];
app.HEditField.Value = 15;
% Create VLabel
app.VLabel = uilabel(app.UIFigure);
app.VLabel.Position = [809 202 250 22];
app.VLabel.Text = 'Output';
% Create ALabel
app.ALabel = uilabel(app.UIFigure);
app.ALabel.Position = [809 237 250 22];
app.ALabel.Text = 'Output';
% Create ButtonGUI
app.ButtonGUI = uibutton(app.UIFigure, 'push');
app.ButtonGUI.ButtonPushedFcn = createCallbackFcn(app, @ButtonPushedFcn, true);
app.ButtonGUI.Position = [359 41 220 40];
app.ButtonGUI.Text = 'Plot With GUI';
% Create ButtonExt
app.ButtonExt = uibutton(app.UIFigure, 'push');
app.ButtonExt.ButtonPushedFcn = createCallbackFcn(app, @ButtonExtPushed, true);
app.ButtonExt.Position = [631 40 220 40];
app.ButtonExt.Text = 'Plot Without GUI (External)';
% Create Initial_VelocityLabel
app.Initial_VelocityLabel = uilabel(app.UIFigure);
app.Initial_VelocityLabel.Position = [817 463 81 22];
app.Initial_VelocityLabel.Text = 'Initial_Velocity';
% Create InitialVelocity
app.InitialVelocity = uieditfield(app.UIFigure, 'numeric');
app.InitialVelocity.Position = [915 463 100 22];
app.InitialVelocity.Value = 25;
% Create AngleLabel
app.AngleLabel = uilabel(app.UIFigure);
app.AngleLabel.Position = [833 430 36 22];
app.AngleLabel.Text = 'Angle';
% Create Angle
app.Angle = uieditfield(app.UIFigure, 'numeric');
app.Angle.Position = [915 422 100 22];
app.Angle.Value = 60;
% Create Max_HeightLabel
app.Max_HeightLabel = uilabel(app.UIFigure);
app.Max_HeightLabel.Position = [817 328 69 22];
app.Max_HeightLabel.Text = 'Max_Height';
% Create MaxHeight
app.MaxHeight = uieditfield(app.UIFigure, 'numeric');
app.MaxHeight.Position = [911 328 100 22];
% Create Time_of_FlightLabel
app.Time_of_FlightLabel = uilabel(app.UIFigure);
app.Time_of_FlightLabel.Position = [809 280 84 22];
app.Time_of_FlightLabel.Text = 'Time_of_Flight';
% Create TimeOfFlight
app.TimeOfFlight = uieditfield(app.UIFigure, 'numeric');
app.TimeOfFlight.Position = [911 280 100 22];
% Create CalculateButton
app.CalculateButton = uibutton(app.UIFigure, 'push');
app.CalculateButton.ButtonPushedFcn = createCallbackFcn(app, @CalculateButtonPushed, true);
app.CalculateButton.Position = [136 41 168 40];
app.CalculateButton.Text = 'Calculate';
% Create MaxHeightOutput
app.MaxHeightOutput = uilabel(app.UIFigure);
app.MaxHeightOutput.Position = [809 130 239 22];
app.MaxHeightOutput.Text = 'Output';
% Create TOFOutput
app.TOFOutput = uilabel(app.UIFigure);
app.TOFOutput.Position = [809 170 239 22];
app.TOFOutput.Text = 'Output';
% Create LAUNCHCOORDINATESALabel
app.LAUNCHCOORDINATESALabel = uilabel(app.UIFigure);
app.LAUNCHCOORDINATESALabel.BackgroundColor = [0.5216 0.0863 0.8196];
app.LAUNCHCOORDINATESALabel.Position = [29 485 179 22];
app.LAUNCHCOORDINATESALabel.Text = 'LAUNCH COORDINATES A';
% Create Label
app.Label = uilabel(app.UIFigure);
app.Label.BackgroundColor = [0.851 0.4157 0.8196];
app.Label.FontSize = 25;
app.Label.Position = [361 464 320 33];
app.Label.Text = 'Projectile Simulation Project';
% Create Launchz_ALabel
app.Launchz_ALabel = uilabel(app.UIFigure);
app.Launchz_ALabel.Position = [30 371 68 22];
app.Launchz_ALabel.Text = 'Launch z_A';
% Create ZEditField
app.ZEditField = uieditfield(app.UIFigure, 'numeric');
app.ZEditField.Position = [116 370 70 23];
% Create BuildingDataLabel
app.BuildingDataLabel = uilabel(app.UIFigure);
app.BuildingDataLabel.BackgroundColor = [0.5216 0.0863 0.8196];
app.BuildingDataLabel.FontSize = 15;
app.BuildingDataLabel.Position = [29 318 108 22];
app.BuildingDataLabel.Text = 'Building Data';
% Create InputValuesLabel
app.InputValuesLabel = uilabel(app.UIFigure);
app.InputValuesLabel.BackgroundColor = [0.5216 0.0863 0.8196];
app.InputValuesLabel.FontSize = 15;
app.InputValuesLabel.Position = [817 496 87 22];
app.InputValuesLabel.Text = 'Input Values';
% Create OutputValuesLabel
app.OutputValuesLabel = uilabel(app.UIFigure);
app.OutputValuesLabel.BackgroundColor = [0.5216 0.0863 0.8196];
app.OutputValuesLabel.FontSize = 15;
app.OutputValuesLabel.Position = [817 366 99 22];
app.OutputValuesLabel.Text = 'Output Values';
% Create WidthWLabel
app.WidthWLabel = uilabel(app.UIFigure);
app.WidthWLabel.Position = [30 207 58 22];
app.WidthWLabel.Text = 'Width (W)';
% Create Width
app.Width = uieditfield(app.UIFigure, 'numeric');
app.Width.Position = [116 207 72 22];
% Create B_DepthLabel
app.B_DepthLabel = uilabel(app.UIFigure);
app.B_DepthLabel.Position = [30 170 52 22];
app.B_DepthLabel.Text = 'B_Depth';
% Create Building_Depth
app.Building_Depth = uieditfield(app.UIFigure, 'numeric');
app.Building_Depth.Position = [116 170 72 22];
% Create Z_BuildingLabel
app.Z_BuildingLabel = uilabel(app.UIFigure);
app.Z_BuildingLabel.Position = [30 130 62 22];
app.Z_BuildingLabel.Text = 'Z_Building';
% Create Building_z
app.Building_z = uieditfield(app.UIFigure, 'numeric');
app.Building_z.Position = [117 130 70 22];
% Show the figure after all components are created
app.UIFigure.Visible = 'on';
end
end
% App creation and deletion
methods (Access = public)
% Construct app
function app = app1_exportedfinal
% Create UIFigure and components
createComponents(app)
% Register the app with App Designer
registerApp(app, app.UIFigure)
if nargout == 0
clear app
end
end
% Code that executes before app deletion
function delete(app)
% Delete UIFigure when app is deleted
delete(app.UIFigure)
end
end
end
