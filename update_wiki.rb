# frozen_string_literal: true

# デプロイツール
class UpdateWiki
  # リポジトリ
  REPOSITORY = 'RPGMakerMZ'.freeze

  # 作者名
  AUTHOR_NAME = 'pota-gon'.freeze

  # GITHUBのURL
  GITHUB_URL = File.join('https://github.com/', AUTHOR_NAME).freeze
  RAW_URL    = 'https://raw.githubusercontent.com/'.freeze
  BASE_URL   = File.join(RAW_URL, AUTHOR_NAME, REPOSITORY, '/refs/heads/main/').freeze
  WIKI_URL   = File.join(RAW_URL, 'wiki', AUTHOR_NAME).freeze

  # リポジトリのパス
  REPOSITORY_PATH = File.join(File.dirname(__dir__), REPOSITORY).freeze

  # プラグインパス
  PLUGINS_PATH = File.join(REPOSITORY_PATH, 'plugins').freeze

  # 名前
  FIRST_DIR_NAME = {
    '0_Base' => '前提',
    '1_Core' => 'コア',
    '2_System' => 'システム',
    '3_Game' => 'ゲーム',
    '4_UI' => 'UI'
  }
  SUB_DIR_NAME = {
    'Basic' => '基本',
    'System' => 'システム',
    'Battle' => '戦闘',
    'Data' => 'データ',
    'Equip' => '装備',
    'Game' => 'ゲーム',
    'UI' => 'UI',
    'Debug' => 'デバッグ',
    'Start' => 'ゲーム開始',
    'Ex' => '制御文字',
    'Key' => 'キー入力',
    'Max' => '最大値変更',
    'Name' => '名前',
    'Save' => 'セーブ',
    'Switch' => 'スイッチ',
    'Card' => 'カード',
    'Enemy' => '敵',
    'Exp' => '経験値',
    'Troop' => '敵グループ',
    'Item' => 'アイテム',
    'Skill' => 'スキル',
    'State' => 'ステート',
    'Actor' => 'アクター',
    'Class' => '職業',
    'Optimize' => '最強装備',
    'Bgm' => 'BGM',
    'Map' => 'マップ',
    'Party' => 'パーティー',
    'Shop' => 'ショップ',
    'BattleUI' => '戦闘UI',
    'EquipUI' => '装備UI',
    'EventUI' => 'イベントUI',
    'MapUI' => 'マップUI',
    'MenuUI' => 'メニューUI',
    'OptionUI' => 'オプションUI',
    'ShopUI' => 'ショップUI',
    'TitleUI' => 'タイトルUI',
    'Add' => '効果',
    'Extend' => '拡張'
  }

  # 説明
  FIRST_DIR_DESC = {
    '0_Base' => '前提プラグイン',
    '1_Core' => 'コアプラグイン',
    '2_System' => 'システムプラグイン',
    '3_Game' => 'ゲームプラグイン',
    '4_UI' => 'UIプラグイン'
  }

  # プラグイン説明
  PLUGIN_DESC = '@plugindesc'.freeze

  POTA_VERSION_DATE   = %r!.*(Ver.+)\((\d{4}/\d{1,2}/\d{1,2})\)!.freeze
  POTA_LOGICAL_NAME = /(.+) Ver.+/.freeze

  def initialize
    @year = Time.now.year
    @first_dirs = Dir.glob(File.join(PLUGINS_PATH, '*')).select { |p| File.directory?(p) }
  end

  def main
    create_home
    create_sidebar
    create_first
  end

  def create_first
    base_sharp = 1

    @first_dirs.each do |first_path|
      lines = []
      first_dir = File.basename(first_path)
      sharp = '#' * base_sharp
      lines << "#{sharp} #{FIRST_DIR_NAME[first_dir]} (#{first_dir})"
      lines << "#{FIRST_DIR_DESC[first_dir]}"
      lines << ' '

      # ★ first 直下の js ファイルを追加
      root_js_files = Dir.glob(File.join(first_path, '*.js')).sort
      if root_js_files.any?
        lines << create_table_header
        root_js_files.each do |file|
          plugin_path = File.join(BASE_URL, file.sub("#{__dir__.sub('.wiki', '')}/", ''))
          base_name = File.basename(file, '.js')
          markdown = File.join(__dir__, "#{base_name}.md")
          lines << create_table_row(file, base_name, markdown, plugin_path)
        end
        lines << '</table>'
        lines << ''
      end

      # 2階層目以降
      Dir.glob(File.join(first_path, '**/*'))
        .select { |p| File.directory?(p) }
        .sort
        .each do |dir_path|

        depth = dir_path.count('/') - first_path.count('/')
        sharp = '#' * (base_sharp + depth)
        second_dir = File.basename(dir_path)

        lines << "#{sharp} #{second_dir}"

        files = Dir.glob(File.join(dir_path, '*.js')).sort
        if files.any?
          lines << create_table_header
          files.each do |file|
            plugin_path = File.join(BASE_URL, file.sub("#{__dir__.sub('.wiki', '')}/", ''))
            base_name = File.basename(file, '.js')
            markdown = File.join(__dir__, "#{base_name}.md")
            lines << create_table_row(file, base_name, markdown, plugin_path)
          end
          lines << '</table>'
          lines << ''
        end
      end

      lines << '</table>'
      export(File.join(__dir__, "#{first_dir}.md"), lines.join("\n"))
    end
  end

  def create_table_row(path, base_name, markdown, plugin_path)
    lines = ["  <tr>"]

    # サムネイル
    tmp_line = "    <td>".dup

    thumbnail_file = File.join('images', 'Thumbnail', "#{base_name}.png")
    thumbnail_path = File.join(__dir__, thumbnail_file)
    if File.exist?(thumbnail_path)
      tmp_line << "<img src=\"#{File.join(WIKI_URL, REPOSITORY, thumbnail_file)}\" width=360px>"
    end

    tmp_line << "</td>"
    lines << tmp_line

    # 説明
    tmp_line = "    <td>".dup

    tmp_lines = File.readlines(path, chomp: true)
    plugin_desc = ''
    before_line = ''
    helps = []
    help = false
    tmp_lines.each do |line|
      if before_line.include?(PLUGIN_DESC)
        plugin_desc = line
      end

      if before_line.include?("# 概要")
        help = true
      end

      if line.include?("# 使い方") || line.include?("# 基本機能") || line.include?("# 仕様")
        help = false
        helps.delete("")
        break
      end

      if help
        helps << line.gsub('<', '&lt;').gsub('>', '&gt;').strip
      end

      before_line = line
    end

    if File.exist?(markdown)
      download_path = "[ダウンロード(#{base_name}.js)](#{plugin_path})"
      update_md(markdown, plugin_desc, download_path)
    end

    tmp_line << "<strong>#{plugin_desc}</strong><br><br>"

    helps.each_with_index do |help, i|
      if i != 0
        tmp_line << "<br>"
      end
      tmp_line << help
    end
    tmp_line << "<br><br>"

    # ダウンロード・マニュアル
    tmp_line << "<a href=\"#{plugin_path}\">ダウンロード(#{base_name}.js)</a>"
    if File.exist?(markdown)
      tmp_line << %! | <a href="#{base_name}">マニュアル</a>!
    end

    tmp_line << '</td>'
    lines << tmp_line

    lines << '  </tr>'
    lines.join("\n")
  end

  def update_md(markdown, plugin_desc, download_path)
    tmp_lines = File.readlines(markdown, chomp: true)
    lines = []
    first = false
    tmp_lines.each do |line|
      if !first &&line.match?(/\A#\s/)
        tmp_line = "# #{plugin_desc}"
        lines << tmp_line
        first = true
      elsif line.include?("ダウンロード")
        lines << download_path
      else
        lines << line
      end
    end
    export(markdown, lines.join("\n"))
  end

  def create_home
    lines = <<~EOS
# RPGツクールMZのプラグイン
RPGツクールMZのプラグインです。  
ゲーム制作の副産物となるので、ヘルプの記載がないものがあります。

## プラグイン一覧
[プラグイン一括ダウンロード](#{File.join(GITHUB_URL, REPOSITORY, '/archive/main.zip')})

#{create_table_link}

## 利用規約
全てのプラグインはMITライセンスです。  
プラグイン上にライセンスは記載されているので、
普通に導入してもらえれば大丈夫です。

Copyright (c) #{@year} ポテトードラゴン  
Released under the MIT License.  
https://opensource.org/licenses/mit-license.php
    EOS

    export(File.join(__dir__, 'HOME.md'), lines)
  end

  def create_sidebar
    lines = ["* [[Home]]"]
    base_space = 2

    # 1階層目
    @first_dirs.each do |first_path|
      first_dir = File.basename(first_path)
      lines << "  * #{create_first_dir_link(first_dir)}"

      # first_dir 直下から再帰的にツリーを辿る
      walk_dir(first_path, base_space + 2, first_dir, lines)
    end

    export(File.join(__dir__, '_Sidebar.md'), lines.join("\n"))
  end

  def walk_dir(current_path, space, first_dir, lines)
    # current_path 直下のエントリだけを見る
    entries = Dir.children(current_path).map { |name| File.join(current_path, name) }

    # ファイルとディレクトリに分ける
    files, dirs = entries.partition { |path| File.file?(path) }

    # 先にファイル（RandomItem とか）
    files.sort_by { |path| File.basename(path).downcase }.each do |path|
      base_name = File.basename(path, '.js')
      markdown = File.join(__dir__, "#{base_name}.md")
      next unless File.exist?(markdown)

      lines << "#{' ' * space}* [[#{base_name}]]"
    end

    # 次にディレクトリ
    dirs.sort_by { |path| File.basename(path).downcase }.each do |path|
      dir_name = File.basename(path)
      lines << "#{' ' * space}* #{create_sub_dir_link(dir_name, first_dir)}"

      # このディレクトリの中身を、さらに深いインデントで辿る
      walk_dir(path, space + 2, first_dir, lines)
    end
  end

  private

  def show_lines(lines)
    lines.split("\n").each do |line|
      puts line
    end
  end

  def create_first_dir_link(dir, mark = '')
    "#{mark}[#{FIRST_DIR_NAME[dir]} (#{dir})](#{dir})#{mark}"
  end

  def create_sub_dir_link(dir, first_dir)
    dir_name = "#{SUB_DIR_NAME[dir] || SUB_DIR_NAME[dir.capitalize]}"
    # [デバッグ (Debug)](1_Core#デバッグ-debug)
    # "[#{dir_name} (#{dir})](#{first_dir}##{dir_name}-#{dir.downcase})"

    "[#{dir_name} (#{dir})](#{first_dir}##{dir.downcase})"
  end

  def create_table_link
    lines = ['|大分類|説明|小分類|', '|-|-|-|']

    @first_dirs.each do |path|
      next unless File.directory?(path)

      first_dir = File.basename(path)
      tmp_line  = create_first_dir_link(first_dir, '|')
      tmp_line += "#{FIRST_DIR_DESC[first_dir]}|"

      # 小分類リスト生成
      list_html = ""
      current_depth = 0

      dirs = Dir.glob(File.join(path, '**/*')).select { |p| File.directory?(p) }.sort

      dirs.each do |sub_path|
        # 基準ディレクトリからの相対パスで深さを計算
        relative = sub_path.sub(path, "")
        depth = relative.count('/')

        # 深くなった → <ul> を追加
        while current_depth < depth
          list_html += "<ul>"
          current_depth += 1
        end

        # 浅くなった → </ul> を閉じる
        while current_depth > depth
          list_html += "</ul>"
          current_depth -= 1
        end

        sub_dir = File.basename(sub_path)
        list_html += "<li>#{create_sub_dir_link(sub_dir, first_dir)}</li>"
      end

      # 最後に残った階層を閉じる
      while current_depth > 0
        list_html += "</ul>"
        current_depth -= 1
      end

      tmp_line += list_html
      tmp_line += '|'

      lines << tmp_line
    end

    lines.join("\n")
  end

  def create_table_header
    ["<table>", "  <tr>", "    <th>サムネイル</th>", "    <th>説明</th>", "  </tr>"].join("\n")
  end

  def export(path, lines)
    File.open(path, 'wb') do |f|
      lines.split("\n").each do |line|
        f.puts(line)
      end
    end
  end
end

UpdateWiki.new.main if $PROGRAM_NAME == __FILE__
