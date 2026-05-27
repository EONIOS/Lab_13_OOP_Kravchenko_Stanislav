using System;
using System.Drawing;
using System.IO;
using System.Windows.Forms;

namespace Laboratorka13
{
    public partial class Form1 : Form
    {
        TreeView treeView1 = new TreeView();
        ListView listView1 = new ListView();
        TextBox txtInfo = new TextBox();
        TextBox txtFileFilter = new TextBox();
        TextBox txtFolderFilter = new TextBox();
        Label lblFile = new Label();
        Label lblFolder = new Label();
        PictureBox pictureBox1 = new PictureBox();
        RichTextBox richTextBox1 = new RichTextBox();

        public Form1()
        {
            CreateUI();
            LoadDrives();
        }

        private void CreateUI()
        {
            this.Text = "Laboratorka 13";
            this.Width = 1200;
            this.Height = 700;
            this.StartPosition = FormStartPosition.CenterScreen;

            treeView1.Location = new Point(10, 40);
            treeView1.Size = new Size(300, 600);
            treeView1.BeforeExpand += treeView1_BeforeExpand;
            treeView1.AfterSelect += treeView1_AfterSelect;

            lblFolder.Text = "Folder Filter";
            lblFolder.Location = new Point(10, 10);

            txtFolderFilter.Location = new Point(100, 10);
            txtFolderFilter.Width = 200;
            txtFolderFilter.TextChanged += txtFolderFilter_TextChanged;

            lblFile.Text = "File Filter";
            lblFile.Location = new Point(330, 10);

            txtFileFilter.Location = new Point(400, 10);
            txtFileFilter.Width = 200;
            txtFileFilter.TextChanged += txtFileFilter_TextChanged;

            listView1.Location = new Point(330, 40);
            listView1.Size = new Size(450, 250);
            listView1.View = View.Details;
            listView1.FullRowSelect = true;
            listView1.GridLines = true;
            listView1.Columns.Add("Name", 220);
            listView1.Columns.Add("Type", 100);
            listView1.Columns.Add("Size", 100);
            listView1.SelectedIndexChanged += listView1_SelectedIndexChanged;

            txtInfo.Location = new Point(330, 310);
            txtInfo.Size = new Size(450, 120);
            txtInfo.Multiline = true;

            pictureBox1.Location = new Point(800, 40);
            pictureBox1.Size = new Size(350, 250);
            pictureBox1.BorderStyle = BorderStyle.FixedSingle;
            pictureBox1.SizeMode = PictureBoxSizeMode.Zoom;

            richTextBox1.Location = new Point(800, 310);
            richTextBox1.Size = new Size(350, 330);

            this.Controls.Add(treeView1);
            this.Controls.Add(listView1);
            this.Controls.Add(txtInfo);
            this.Controls.Add(txtFileFilter);
            this.Controls.Add(txtFolderFilter);
            this.Controls.Add(lblFile);
            this.Controls.Add(lblFolder);
            this.Controls.Add(pictureBox1);
            this.Controls.Add(richTextBox1);
        }

        private void LoadDrives()
        {
            treeView1.Nodes.Clear();

            foreach (DriveInfo drive in DriveInfo.GetDrives())
            {
                TreeNode node = new TreeNode(drive.Name);
                node.Tag = drive.Name;
                node.Nodes.Add("...");
                treeView1.Nodes.Add(node);
            }
        }

        private void treeView1_BeforeExpand(object sender, TreeViewCancelEventArgs e)
        {
            e.Node.Nodes.Clear();

            try
            {
                string path = e.Node.Tag.ToString();

                string[] dirs = Directory.GetDirectories(path);

                foreach (string dir in dirs)
                {
                    DirectoryInfo info = new DirectoryInfo(dir);

                    if (txtFolderFilter.Text != "")
                    {
                        if (!info.Name.ToLower().Contains(txtFolderFilter.Text.ToLower()))
                            continue;
                    }

                    TreeNode node = new TreeNode(info.Name);
                    node.Tag = info.FullName;
                    node.Nodes.Add("...");
                    e.Node.Nodes.Add(node);
                }
            }
            catch
            {

            }
        }

        private void treeView1_AfterSelect(object sender, TreeViewEventArgs e)
        {
            LoadFiles(e.Node.Tag.ToString());
            ShowFolderInfo(e.Node.Tag.ToString());
        }

        private void LoadFiles(string path)
        {
            listView1.Items.Clear();

            try
            {
                string[] files = Directory.GetFiles(path);

                foreach (string file in files)
                {
                    FileInfo info = new FileInfo(file);

                    if (txtFileFilter.Text != "")
                    {
                        if (!info.Name.ToLower().Contains(txtFileFilter.Text.ToLower()))
                            continue;
                    }

                    ListViewItem item = new ListViewItem(info.Name);
                    item.SubItems.Add(info.Extension);
                    item.SubItems.Add((info.Length / 1024) + " KB");
                    item.Tag = info.FullName;

                    listView1.Items.Add(item);
                }
            }
            catch
            {

            }
        }

        private void ShowFolderInfo(string path)
        {
            try
            {
                DirectoryInfo dir = new DirectoryInfo(path);

                txtInfo.Text =
                    "Folder: " + dir.Name + Environment.NewLine +
                    "Path: " + dir.FullName + Environment.NewLine +
                    "Created: " + dir.CreationTime + Environment.NewLine +
                    "Last Access: " + dir.LastAccessTime + Environment.NewLine +
                    "Last Write: " + dir.LastWriteTime;
            }
            catch
            {

            }
        }

        private void ShowFileInfo(string path)
        {
            try
            {
                FileInfo file = new FileInfo(path);

                txtInfo.Text =
                    "File: " + file.Name + Environment.NewLine +
                    "Extension: " + file.Extension + Environment.NewLine +
                    "Size: " + file.Length + " bytes" + Environment.NewLine +
                    "Created: " + file.CreationTime + Environment.NewLine +
                    "Attributes: " + file.Attributes;

                pictureBox1.Image = null;
                richTextBox1.Clear();

                string ext = file.Extension.ToLower();

                if (ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".bmp")
                {
                    pictureBox1.Image = Image.FromFile(path);
                }

                if (ext == ".txt" || ext == ".cs" || ext == ".json")
                {
                    richTextBox1.Text = File.ReadAllText(path);
                }
            }
            catch
            {

            }
        }

        private void listView1_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (listView1.SelectedItems.Count == 0)
                return;

            string path = listView1.SelectedItems[0].Tag.ToString();

            ShowFileInfo(path);
        }

        private void txtFileFilter_TextChanged(object sender, EventArgs e)
        {
            if (treeView1.SelectedNode != null)
            {
                LoadFiles(treeView1.SelectedNode.Tag.ToString());
            }
        }

        private void txtFolderFilter_TextChanged(object sender, EventArgs e)
        {
            LoadDrives();
        }
    }
}
