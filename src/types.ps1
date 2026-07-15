# BatchAV Studio - shared .NET types
# FileItem implements INotifyPropertyChanged so DataGrid rows update live during jobs.

if (-not ('BatchAV.FileItem' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;

namespace BatchAV
{
    public class FileItem : INotifyPropertyChanged
    {
        public string Name { get; set; }
        public string FullName { get; set; }
        public string BaseName { get; set; }
        public string Ext { get; set; }
        public string Kind { get; set; }
        public double SizeMB { get; set; }

        private bool _isSelected;
        public bool IsSelected
        {
            get { return _isSelected; }
            set { _isSelected = value; OnPropertyChanged("IsSelected"); }
        }

        private string _status = "";
        public string Status
        {
            get { return _status; }
            set { _status = value; OnPropertyChanged("Status"); }
        }

        private string _detail = "";
        public string Detail
        {
            get { return _detail; }
            set { _detail = value; OnPropertyChanged("Detail"); }
        }

        public event PropertyChangedEventHandler PropertyChanged;
        private void OnPropertyChanged(string name)
        {
            var h = PropertyChanged;
            if (h != null) h(this, new PropertyChangedEventArgs(name));
        }
    }
}
'@
}
