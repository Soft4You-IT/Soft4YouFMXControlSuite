unit Soft4You.FMX.Controls.Skeleton.Design;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YSkeleton - component editor for the form designer
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  DesignEditors,
  DesignIntf;

type
  /// <summary>
  /// Component editor of TS4YSkeleton: a command of the context menu of the component shows and hides the preview of the skeleton over its target in the form designer.
  /// </summary>
  /// <remarks>
  /// The preview is drawn still and does not take the mouse, so that the controls under it can be selected, and it is made when it is shown and freed when it is hidden: it is not part of the form and is not saved in it. A double click on the component runs the command too.
  /// </remarks>
  TS4YSkeletonEditor = class(TComponentEditor)
  public
    /// <summary>Shows the preview if it is hidden, hides it if it is shown.</summary>
    procedure ExecuteVerb(Index: Integer); override;
    /// <summary>Returns the text of the command: Show preview or Hide preview.</summary>
    function GetVerb(Index: Integer): string; override;
    /// <summary>Returns 1: the command that shows and hides the preview.</summary>
    function GetVerbCount: Integer; override;
  end;

implementation

uses
  Soft4You.FMX.Controls.Skeleton,
  Soft4You.FMX.Controls.Skeleton.Strings;

const
  C_PREVIEW_VERB = 0;
  C_VERB_COUNT = 1;

{ TS4YSkeletonEditor }

procedure TS4YSkeletonEditor.ExecuteVerb(Index: Integer);
var
  LSkeleton: TS4YSkeleton;
begin
  if Index <> C_PREVIEW_VERB then
  begin
    Exit;
  end;

  LSkeleton := TS4YSkeleton(Component);

  if LSkeleton.PreviewVisible then
  begin
    LSkeleton.HidePreview;
  end
  else
  begin
    LSkeleton.ShowPreview;
  end;
end;

function TS4YSkeletonEditor.GetVerb(Index: Integer): string;
begin
  Result := '';

  if Index = C_PREVIEW_VERB then
  begin
    if TS4YSkeleton(Component).PreviewVisible then
    begin
      Result := S_SKELETON_HIDE_PREVIEW;
    end
    else
    begin
      Result := S_SKELETON_SHOW_PREVIEW;
    end;
  end;
end;

function TS4YSkeletonEditor.GetVerbCount: Integer;
begin
  Result := C_VERB_COUNT;
end;

end.
