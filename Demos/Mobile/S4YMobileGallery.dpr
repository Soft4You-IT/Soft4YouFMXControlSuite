program S4YMobileGallery;

uses
  System.StartUpCopy,
  FMX.Forms,
  MobileGalleryMain in 'MobileGalleryMain.pas' {MobileGalleryForm},
  MobileGalleryPopoverFrame in 'MobileGalleryPopoverFrame.pas' {GalleryPopoverFrame: TFrame};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TMobileGalleryForm, MobileGalleryForm);
  Application.Run;
end.
