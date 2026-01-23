class ChangeContactsAddPolymorphicType < ActiveRecord::Migration[7.2]
  def change
    # Remove the existing contact_id column
    remove_column :contacts, :contact_id, :bigint

    # Add polymorphic references for contactable (for both users and groups)
    add_reference :contacts, :contactable, polymorphic: true, index: true

    # Add a unique index to enforce uniqueness of user-contactable pairs
    add_index :contacts, [:user_id, :contactable_id, :contactable_type], unique: true, name: "index_contacts_on_user_and_contactable"
  end
end
