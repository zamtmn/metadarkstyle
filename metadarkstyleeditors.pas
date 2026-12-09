{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit MetaDarkStyleEditors;

{$warn 5023 off : no warning about unused units}
interface

uses
  MetaDarkStylePropertyEditors, LazarusPackageIntf;

implementation

procedure Register;
begin
  RegisterUnit('MetaDarkStylePropertyEditors',
    @MetaDarkStylePropertyEditors.Register);
end;

initialization
  RegisterPackage('MetaDarkStyleEditors', @Register);
end.
