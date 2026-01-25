class AddModeToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :mode, :integer, default: 0, null: false
  end
end
